import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:crypto_alert/features/notifications/domain/usecases/send_test_email_usecase.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/account_settings_bloc.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/push_notification/push_notification_bloc.dart';
import 'package:crypto_alert/features/auth/domain/usecases/get_device_token_status_usecase.dart';
import 'package:crypto_alert/features/auth/domain/usecases/register_firebase_token_usecase.dart';
import 'package:crypto_alert/features/notifications/domain/usecases/send_test_push_notification_usecase.dart';

initSettingsInjections() {
  sl.registerFactory(
    () => AccountSettingsBloc(
      getSessionUseCase: sl(),
      getCurrentSubscriptionUseCase: sl(),
    ),
  );

  sl.registerSingleton(
    SendTestEmailUseCase(
      notificationsRepository: sl(),
    ),
  );

  // Registrar el BLoC de notificaciones push
  sl.registerFactory<PushNotificationBloc>(
    () => PushNotificationBloc(
      getDeviceTokenStatusUseCase: sl<GetDeviceTokenStatusUseCase>(),
      registerFirebaseTokenUseCase: sl<RegisterFirebaseTokenUseCase>(),
      sendTestPushNotificationUseCase: sl<SendTestPushNotificationUseCase>(),
    ),
  );

  // Registrar el UseCase para enviar notificación push de prueba
  sl.registerLazySingleton<SendTestPushNotificationUseCase>(
    () => SendTestPushNotificationUseCase(sl<NotificationsRepository>()),
  );
}
