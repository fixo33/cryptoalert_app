import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/features/plans/data/data_sources/abstract_plan_api.dart';
import 'package:tradevigil/features/plans/data/data_sources/plan_impl_api.dart';
import 'package:tradevigil/features/plans/data/repositories/plan_repository_impl.dart';
import 'package:tradevigil/features/plans/domain/repositories/plan_repository.dart';
import 'package:tradevigil/features/plans/domain/usecases/get_plans_usecases.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_bloc.dart';
import 'package:tradevigil/features/subscriptions/data/data_sources/in_app_purchase_service.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/buy_subscription_usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/change_plan_usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/get_current_subscription_usecase.dart';

initPlanInjections() {
  // Register the PlanRepository as a singleton in the injector
  sl.registerSingleton<AbstractPlanApi>(PlanImplApi(sl<DioClient>()));
  sl.registerSingleton<PlanRepository>(
      PlanRepositoryImpl(sl<AbstractPlanApi>()));

  sl.registerFactory(() => GetPlansUseCase(sl<PlanRepository>()));

  // UseCases
  sl.registerLazySingleton(
      () => BuySubscriptionUseCase(sl<InAppPurchaseService>()));

  sl.registerFactory(() => PlansBloc(
      getPlansUseCase: sl<GetPlansUseCase>(),
      getCurrentSubscriptionUseCase: sl<GetCurrentSubscriptionUseCase>(),
      changePlanUseCase: sl<ChangePlanUseCase>(),
      buySubscriptionUseCase: sl()));
}
