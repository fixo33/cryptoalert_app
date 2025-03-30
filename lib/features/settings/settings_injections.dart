import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/features/notifications/domain/usecases/send_test_email_usecase.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/account_settings_bloc.dart';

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
}
