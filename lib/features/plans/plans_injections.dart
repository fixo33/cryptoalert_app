import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/features/plans/data/data_sources/abstract_plan_api.dart';
import 'package:crypto_alert/features/plans/data/data_sources/plan_impl_api.dart';
import 'package:crypto_alert/features/plans/data/repositories/plan_repository_impl.dart';
import 'package:crypto_alert/features/plans/domain/repositories/plan_repository.dart';

initPlanInjections() {
  // Register the PlanRepository as a singleton in the injector
  sl.registerSingleton<AbstractPlanApi>(PlanImplApi(sl<DioClient>()));
  sl.registerSingleton<PlanRepository>(
      PlanRepositoryImpl(sl<AbstractPlanApi>()));
}
