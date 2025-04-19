import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/features/subscriptions/data/data_sources/abstract_subscription_api.dart';
import 'package:tradevigil/features/subscriptions/data/data_sources/subscription_impl_api.dart';
import 'package:tradevigil/features/subscriptions/data/repositories/subscription_repository_impl.dart';
import 'package:tradevigil/features/subscriptions/domain/repositories/subscription_repository.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/create_subscription_usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/renew_subscription_usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/change_plan_usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/get_current_subscription_usecase.dart';
import 'package:tradevigil/features/subscriptions/data/data_sources/in_app_purchase_service.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/buy_subscription_usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/restore_purchases_usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/usecases/get_alert_limit_status_usecase.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_bloc.dart';

initSubscriptionInjections() {
  // Register the Subscription API as a singleton
  sl.registerSingleton<AbstractSubscriptionApi>(
    SubscriptionImplApi(sl<DioClient>()),
  );

  // Register the SubscriptionRepository as a singleton
  sl.registerSingleton<SubscriptionRepository>(
    SubscriptionRepositoryImpl(sl<AbstractSubscriptionApi>()),
  );

  // Register the usecases as factories
  sl.registerFactory(
      () => CreateSubscriptionUseCase(sl<SubscriptionRepository>()));
  sl.registerFactory(
      () => RenewSubscriptionUseCase(sl<SubscriptionRepository>()));
  sl.registerFactory(() => ChangePlanUseCase(sl<SubscriptionRepository>()));
  sl.registerFactory(
      () => GetCurrentSubscriptionUseCase(sl<SubscriptionRepository>()));
  sl.registerFactory(
      () => GetAlertLimitStatusUseCase(sl<SubscriptionRepository>()));

  // AlertLimitBloc para el banner de límite de alertas
  sl.registerFactory(() => AlertLimitBloc(sl<GetAlertLimitStatusUseCase>()));

  // Agregar casos de uso para compras in-app
  sl.registerFactory(() => BuySubscriptionUseCase(sl<InAppPurchaseService>()));
  sl.registerFactory(() => RestorePurchasesUseCase(sl<InAppPurchaseService>()));
}
