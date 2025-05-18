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

part '../events/login_event.dart';
part '../states/login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginUseCase loginUseCase;

  LoginBloc({required this.loginUseCase}) : super(LoginInitial()) {
    on<LoginSubmitted>((event, emit) async {
      emit(LoginLoading());
      final Either<Failure, AuthResponse> result = await loginUseCase(
          LoginParams(email: event.email, password: event.password));
      if (result.isLeft()) {
        final failure = result.fold((l) => l, (r) => null);
        emit(LoginFailure(
            message: failure?.firstMessage ?? 'Error desconocido'));
      } else {
        final authResponse = result.fold((l) => null, (r) => r)!;
        // Guarda el token de forma persistente
        await sl<TokenRepository>().saveToken(authResponse.token!);
        emit(LoginSuccess(authResponse: authResponse));
        sl<AuthBloc>().add(AuthLoggedIn(authResponse: authResponse));
        await SubscriptionStatusManager().refresh();
      }
    });
  }
}
