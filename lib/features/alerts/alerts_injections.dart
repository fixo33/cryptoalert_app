import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/features/alerts/data/data_sources/abstract_alert_api.dart';
import 'package:crypto_alert/features/alerts/data/data_sources/alert_impl_api.dart';
import 'package:crypto_alert/features/alerts/data/repositories/alert_repository_impl.dart';
import 'package:crypto_alert/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alert_form_bloc/alert_form_bloc.dart';

initAlertInjections() {
  sl.registerLazySingleton<AbstractAlertRepository>(
      () => AlertRepositoryImpl(sl<AbstractAlertApi>()));

  sl.registerLazySingleton<AbstractAlertApi>(
      () => AlertImplApi(sl<DioClient>()));

  sl.registerFactory<AlertFormBloc>(() => AlertFormBloc());
}
