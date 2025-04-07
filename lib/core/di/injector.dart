// lib/core/di/injector.dart
import 'package:crypto_alert/core/service/firebase_service.dart';
import 'package:crypto_alert/core/utils/notification_helper.dart';
import 'package:crypto_alert/features/alerts/alerts_injections.dart';
import 'package:crypto_alert/features/auth/auth_injections.dart';
import 'package:crypto_alert/features/auth/domain/usecases/register_firebase_token_usecase.dart';
import 'package:crypto_alert/features/brokers/broker_injections.dart';
import 'package:crypto_alert/features/contact/contact_injections.dart';
import 'package:crypto_alert/features/notifications/notifications_injections.dart';
import 'package:crypto_alert/features/pairs/pair_injections.dart';
import 'package:crypto_alert/features/plans/plans_injections.dart';
import 'package:crypto_alert/features/settings/settings_injections.dart';
import 'package:crypto_alert/features/subscriptions/subscriptions_injections.dart';
import 'package:crypto_alert/shared/app_injections.dart';
import 'package:crypto_alert/shared/domain/repositories/token_repository.dart';
import 'package:get_it/get_it.dart';
import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto_alert/features/subscriptions/data/data_sources/in_app_purchase_service.dart';

final sl = GetIt.instance;

setupDependencies() async {
  await initSharedPrefsInjections();
  await initAppInjections();
  // Registra DioClient como singleton
  sl.registerSingleton<DioClient>(DioClient(sl<TokenRepository>()));

  initAuthInjections();
  initNotificationsInjections();
  initPlanInjections();
  initAlertInjections();
  initBrokerInjections();
  initPairInjections();
  initSettingsInjections();
  initSubscriptionInjections();
  initContactInjections();

  // Registrar el servicio de compras in-app
  sl.registerLazySingleton<InAppPurchaseService>(() => InAppPurchaseService());

  sl.registerLazySingleton<FirebaseService>(() => FirebaseService(
      registerFirebaseTokenUseCase: sl<RegisterFirebaseTokenUseCase>()));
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
