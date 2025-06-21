import 'package:bloc/bloc.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/service/subscription_status_manager.dart';
import 'package:tradevigil/data/models/auth_response.dart';
import 'package:tradevigil/features/auth/domain/usecases/login_usecase.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:tradevigil/core/utils/device_utils.dart';
import 'package:tradevigil/features/auth/domain/usecases/get_device_token_status_usecase.dart';
import 'package:tradevigil/features/auth/domain/usecases/login_with_google_usecase.dart';
import 'package:tradevigil/features/auth/domain/usecases/register_firebase_token_usecase.dart';
import 'package:tradevigil/features/auth/domain/models/token_status_dto.dart';
import 'package:tradevigil/features/auth/domain/models/create_device_token_dto.dart';
import 'dart:io';

part '../events/login_event.dart';
part '../states/login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUseCase loginUseCase;
  final LoginWithGoogleUseCase loginWithGoogleUseCase;

  LoginBloc({required this.loginUseCase, required this.loginWithGoogleUseCase})
      : super(LoginInitial()) {
    on<LoginSubmitted>((event, emit) async {
      emit(LoginLoading());
      final Either<Failure, AuthResponse> result = await loginUseCase(
          LoginParams(email: event.email, password: event.password));
      if (result.isLeft()) {
        final failure = result.fold((l) => l, (r) => null);
        emit(LoginFailure(
            message: failure?.firstMessage ?? 'Error desconocido'));
      } else {
        await _handleLoginSuccess(result, emit);
      }
    });

    on<GoogleLoginSubmitted>((event, emit) async {
      emit(LoginLoading());
      final Either<Failure, AuthResponse> result = await loginWithGoogleUseCase(
          LoginWithGoogleParams(idToken: event.idToken));

      if (result.isLeft()) {
        final failure = result.fold((l) => l, (r) => null);
        emit(LoginFailure(
            message: failure?.firstMessage ?? 'Error desconocido'));
      } else {
        await _handleLoginSuccess(result, emit);
      }
    });
  }

  Future<void> _handleLoginSuccess(
      Either<Failure, AuthResponse> result, Emitter<LoginState> emit) async {
    final authResponse = result.fold((l) => null, (r) => r)!;
    // Guarda el token de forma persistente
    await sl<TokenRepository>().saveToken(authResponse.token!);
    emit(LoginSuccess(authResponse: authResponse));
    sl<AuthBloc>().add(AuthLoggedIn(authResponse: authResponse));
    await SubscriptionStatusManager().refresh();

    // Intentar registrar el dispositivo para push solo si no está registrado
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken != null) {
        final deviceId = await DeviceUtils.getDeviceId();
        final platform = Platform.isAndroid
            ? 'android'
            : Platform.isIOS
                ? 'ios'
                : 'unknown';
        final userId = authResponse.user.id;
        if (userId == null) return; // No registrar si no hay userId
        // Verificar si ya está registrado
        final statusResult = await sl<GetDeviceTokenStatusUseCase>()(
          TokenStatusDto(deviceId: deviceId),
        );
        bool needsRegister = true;
        statusResult.fold(
          (failure) {
            needsRegister = true; // Si hay error, intenta registrar
          },
          (tokenStatus) {
            needsRegister = !tokenStatus.registered;
          },
        );
        if (needsRegister) {
          final deviceTokenDto = CreateDeviceTokenDto(
            userId: userId,
            token: fcmToken,
            platform: platform,
            createdAt: DateTime.now(),
            deviceId: deviceId,
          );
          await sl<RegisterFirebaseTokenUseCase>()(
            RegisterFirebaseTokenParams(deviceTokenDto: deviceTokenDto),
          );
        }
      }
    } catch (e) {
      // Si falla, el usuario podrá reintentar desde settings
    }
  }
}
