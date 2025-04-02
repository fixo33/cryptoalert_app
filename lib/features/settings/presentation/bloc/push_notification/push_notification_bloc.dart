import 'dart:io';
import 'package:crypto_alert/features/auth/domain/models/token_status_dto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/core/utils/device_utils.dart';
import 'package:crypto_alert/features/auth/domain/usecases/register_firebase_token_usecase.dart';
import 'package:crypto_alert/features/auth/domain/usecases/get_device_token_status_usecase.dart';
import 'package:crypto_alert/features/auth/domain/models/create_device_token_dto.dart';
import 'package:crypto_alert/features/notifications/domain/usecases/send_test_push_notification_usecase.dart';
import 'package:permission_handler/permission_handler.dart';
import './push_notification_event.dart';
import './push_notification_state.dart';

class PushNotificationBloc
    extends Bloc<PushNotificationEvent, PushNotificationState> {
  final GetDeviceTokenStatusUseCase getDeviceTokenStatusUseCase;
  final RegisterFirebaseTokenUseCase registerFirebaseTokenUseCase;
  final SendTestPushNotificationUseCase sendTestPushNotificationUseCase;
  final FirebaseMessaging firebaseMessaging;

  PushNotificationBloc({
    required this.getDeviceTokenStatusUseCase,
    required this.registerFirebaseTokenUseCase,
    required this.sendTestPushNotificationUseCase,
    FirebaseMessaging? firebaseMessaging,
  })  : firebaseMessaging = firebaseMessaging ?? FirebaseMessaging.instance,
        super(PushNotificationInitial()) {
    on<CheckPushPermissionEvent>(_onCheckPushPermission);
    on<CheckTokenStatusEvent>(_onCheckTokenStatus);
    on<RegisterDeviceTokenEvent>(_onRegisterDeviceToken);
    on<SendTestPushNotificationEvent>(_onSendTestNotification);
    on<ToggleNotificationsEvent>(_onToggleNotifications);
  }

  Future<void> _onCheckPushPermission(
    CheckPushPermissionEvent event,
    Emitter<PushNotificationState> emit,
  ) async {
    emit(PushNotificationLoading());
    try {
      final permissionStatus = await _checkPermissions();
      emit(PushPermissionChecked(hasPermission: permissionStatus));
    } catch (e) {
      emit(PushNotificationError(message: e.toString()));
    }
  }

  Future<void> _onCheckTokenStatus(
    CheckTokenStatusEvent event,
    Emitter<PushNotificationState> emit,
  ) async {
    emit(PushNotificationLoading());
    try {
      final hasPermission = await _checkPermissions();
      final deviceId = await DeviceUtils.getDeviceId();
      final result = await getDeviceTokenStatusUseCase(
        TokenStatusDto(
          deviceId: deviceId,
        ),
      );
      // get token firebase
      final tokenFirebase = await firebaseMessaging.getToken();
      if (tokenFirebase == null) {
        emit(const PushNotificationError(
            message: 'No se pudo obtener el token de Firebase'));
        return;
      }
      result.fold(
        (failure) => emit(PushNotificationError(
            message: failure.firstMessage)),
        (tokenStatus) => emit(TokenStatusChecked(
          tokenStatus: tokenStatus,
          hasPermission: hasPermission,
          tokenFirebase: tokenFirebase,
        )),
      );
    } catch (e) {
      emit(PushNotificationError(message: e.toString()));
    }
  }

  Future<void> _onRegisterDeviceToken(
    RegisterDeviceTokenEvent event,
    Emitter<PushNotificationState> emit,
  ) async {
    emit(PushNotificationLoading());
    try {
      final deviceTokenDto = CreateDeviceTokenDto(
        token: event.token,
        platform: event.platform,
        deviceId: event.deviceId,
        createdAt: DateTime.now(),
        userId: '',
      );

      final result = await registerFirebaseTokenUseCase(
        RegisterFirebaseTokenParams(deviceTokenDto: deviceTokenDto),
      );

      result.fold(
        (failure) => emit(PushNotificationError(
            message: failure.firstMessage)),
        (_) => emit(const TokenRegistered(success: true)),
      );

      add(CheckTokenStatusEvent());
    } catch (e) {
      emit(PushNotificationError(message: e.toString()));
    }
  }

  Future<void> _onSendTestNotification(
    SendTestPushNotificationEvent event,
    Emitter<PushNotificationState> emit,
  ) async {
    emit(PushNotificationLoading());
    try {
      final result = await sendTestPushNotificationUseCase(NoParams());
      result.fold(
        (failure) => emit(PushNotificationError(
            message: failure.firstMessage)),
        (_) {
          emit(TestNotificationSent());
          add(CheckTokenStatusEvent());
        },
      );
    } catch (e) {
      emit(PushNotificationError(message: e.toString()));
    }
  }

  Future<void> _onToggleNotifications(
    ToggleNotificationsEvent event,
    Emitter<PushNotificationState> emit,
  ) async {
    emit(PushNotificationLoading());
    try {
      if (event.enable) {
        final permissionStatus = await Permission.notification.request();
        if (!permissionStatus.isGranted) {
          if (permissionStatus.isPermanentlyDenied) {
            emit(const PushNotificationError(
                message:
                    'Permisos denegados permanentemente. Actualiza la configuración de tu dispositivo.'));
            return;
          }
          emit(const PushNotificationError(
              message:
                  'Necesitas aceptar los permisos para recibir notificaciones'));
          return;
        }

        final token = await firebaseMessaging.getToken();
        if (token == null) {
          emit(const PushNotificationError(
              message: 'No se pudo obtener el token de Firebase'));
          return;
        }

        final deviceId = await DeviceUtils.getDeviceId();
        final platform = Platform.isAndroid
            ? 'android'
            : Platform.isIOS
                ? 'ios'
                : 'unknown';

        add(RegisterDeviceTokenEvent(
          token: token,
          platform: platform,
          deviceId: deviceId,
        ));
      } else {
        add(CheckTokenStatusEvent());
      }
    } catch (e) {
      emit(PushNotificationError(message: e.toString()));
    }
  }

  Future<bool> _checkPermissions() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }
}
