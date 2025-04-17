import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/features/alert_history/data/datasources/alert_history_api.dart';
import 'package:tradevigil/features/alert_history/data/repositories/alert_history_repository_impl.dart';
import 'package:tradevigil/features/alert_history/domain/repositories/alert_history_repository.dart';
import 'package:tradevigil/features/alert_history/domain/usecases/get_alert_history_paginated_usecase.dart';
import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_bloc.dart';
import 'package:tradevigil/features/pairs/domain/repositories/abstract_pair_repository.dart';

void initAlertHistoryInjections() {
  // API
  sl.registerLazySingleton<AlertHistoryApi>(() => AlertHistoryApiImpl(sl()));

  // Repository
  sl.registerLazySingleton<AlertHistoryRepository>(
      () => AlertHistoryRepositoryImpl(api: sl<AlertHistoryApi>()));

  // UseCase (requiere el repositorio de pares para imágenes)
  sl.registerLazySingleton<GetAlertHistoryPaginatedUseCase>(() =>
      GetAlertHistoryPaginatedUseCase(
          sl<AlertHistoryRepository>(), sl<AbstractPairRepository>()));

  // Bloc
  sl.registerFactory<AlertHistoryBloc>(() => AlertHistoryBloc(
      getAlertHistoryPaginatedUseCase: sl<GetAlertHistoryPaginatedUseCase>()));
}
