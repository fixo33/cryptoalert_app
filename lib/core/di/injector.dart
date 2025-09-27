import 'package:tradevigil/core/service/firebase_service.dart';
import 'package:tradevigil/core/service/analytics_service.dart';
import 'package:tradevigil/core/utils/notification_helper.dart';
import 'package:tradevigil/features/alert_history/alert_history_injections.dart';
import 'package:tradevigil/features/alerts/alerts_injections.dart';
import 'package:tradevigil/features/auth/auth_injections.dart';
import 'package:tradevigil/features/auth/domain/usecases/register_firebase_token_usecase.dart';
import 'package:tradevigil/features/brokers/broker_injections.dart';
import 'package:tradevigil/features/contact/contact_injections.dart';
import 'package:tradevigil/features/notifications/notifications_injections.dart';
import 'package:tradevigil/features/pairs/pair_injections.dart';
import 'package:tradevigil/features/plans/plans_injections.dart';
import 'package:tradevigil/features/settings/settings_injections.dart';
import 'package:tradevigil/features/subscriptions/subscriptions_injections.dart';
import 'package:tradevigil/features/transaction/transaction_injections.dart';
import 'package:tradevigil/features/user/user_injections.dart';
import 'package:tradevigil/features/image_analysis/image_analysis_injections.dart';
import 'package:tradevigil/shared/app_injections.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';
import 'package:get_it/get_it.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tradevigil/features/subscriptions/data/data_sources/in_app_purchase_service.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';

final sl = GetIt.instance;

setupDependencies() async {
  await initSharedPrefsInjections();
  await initAppInjections();
  // Registra DioClient como singleton
  sl.registerSingleton<DioClient>(DioClient(sl<TokenRepository>()));

  initAuthInjections();
  initUserInjections();
  initNotificationsInjections();
  initPlanInjections();
  initAlertInjections();
  initBrokerInjections();
  initPairInjections();
  initSettingsInjections();
  initSubscriptionInjections();
  initTransactionInjections();
  initContactInjections();
  initAlertHistoryInjections();
  initImageAnalysisInjections();

  // Registrar el servicio de compras in-app
  sl.registerLazySingleton<InAppPurchaseService>(() => InAppPurchaseService());

  sl.registerLazySingleton<FirebaseService>(() => FirebaseService(
      registerFirebaseTokenUseCase: sl<RegisterFirebaseTokenUseCase>()));

  sl.registerLazySingleton<AdInterstitialManager>(
      () => AdInterstitialManager());

  sl.registerLazySingleton<AnalyticsService>(
      () => DefaultAnalyticsService());
}

initSharedPrefsInjections() async {
  sl.registerSingletonAsync<SharedPreferences>(() async {
    return await SharedPreferences.getInstance();
  });
  await sl.isReady<SharedPreferences>();
  // Agrega esta línea en setupDependencies():
  sl.registerSingleton<NotificationHelper>(
    NotificationHelper(),
  );
}
