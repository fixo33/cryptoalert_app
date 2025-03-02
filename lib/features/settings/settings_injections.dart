import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/features/auth/domain/usecases/get_session_usecase.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/account_settings_bloc.dart';

initSettingsInjections() {
  sl.registerFactory(
    () => AccountSettingsBloc(
      getSessionUseCase: sl(),
    ),
  );
}
