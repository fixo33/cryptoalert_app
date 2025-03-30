import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/features/alerts/data/data_sources/abstract_alert_api.dart';
import 'package:crypto_alert/features/alerts/data/data_sources/alert_impl_api.dart';
import 'package:crypto_alert/features/alerts/data/repositories/alert_repository_impl.dart';
import 'package:crypto_alert/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:crypto_alert/features/alerts/domain/usecases/get_user_active_alerts_paginated_usecase.dart';
import 'package:crypto_alert/features/alerts/domain/usecases/get_user_history_alerts_paginated_usecase.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alert_form_bloc/alert_form_bloc.dart';
import 'package:crypto_alert/features/alerts/domain/usecases/create_alert_usecase.dart';
import 'package:crypto_alert/features/alerts/domain/usecases/get_all_alerts_usecase.dart';
import 'package:crypto_alert/features/alerts/domain/usecases/delete_alert_usecase.dart';
import 'package:crypto_alert/features/alerts/domain/usecases/update_alert_usecase.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/history_alerts_bloc/history_alerts_bloc.dart';

initAlertInjections() {
  sl.registerLazySingleton<AbstractAlertRepository>(
      () => AlertRepositoryImpl(sl<AbstractAlertApi>()));

  sl.registerLazySingleton<AbstractAlertApi>(
      () => AlertImplApi(sl<DioClient>()));

  // Agregar inyección para casos de uso de alerts
  sl.registerLazySingleton<CreateAlertUseCase>(
      () => CreateAlertUseCase(sl<AbstractAlertRepository>()));
  sl.registerLazySingleton<GetAllAlertsUseCase>(
      () => GetAllAlertsUseCase(sl<AbstractAlertRepository>()));
  sl.registerLazySingleton<DeleteAlertUseCase>(
      () => DeleteAlertUseCase(sl<AbstractAlertRepository>()));
  sl.registerLazySingleton<UpdateAlertUseCase>(
      () => UpdateAlertUseCase(sl<AbstractAlertRepository>()));
  sl.registerLazySingleton<GetUserActiveAlertsPaginatedUseCase>(() =>
      GetUserActiveAlertsPaginatedUseCase(sl<AbstractAlertRepository>(), sl()));

  sl.registerLazySingleton<GetUserHistoryAlertsPaginatedUseCase>(
      () => GetUserHistoryAlertsPaginatedUseCase(sl(), sl()));

  sl.registerFactory<AlertFormBloc>(() => AlertFormBloc());

  sl.registerFactory<HistoryAlertsBloc>(
      () => HistoryAlertsBloc(getUserHistoryAlertsPaginatedUseCase: sl()));

  // Agregar inyección para AlertsBloc
  sl.registerLazySingleton<AlertsBloc>(() => AlertsBloc(
        createAlertUseCase: sl<CreateAlertUseCase>(),
        getAllAlertsUseCase: sl<GetAllAlertsUseCase>(),
        deleteAlertUseCase: sl<DeleteAlertUseCase>(),
        updateAlertUseCase: sl<UpdateAlertUseCase>(),
      ));
}
