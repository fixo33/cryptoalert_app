import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/network/dio_client.dart';
// ...existing imports...
import 'package:crypto_alert/features/notifications/data/data_sources/notifications_api.dart';
import 'package:crypto_alert/features/notifications/data/data_sources/notifications_api_impl.dart';
import 'package:crypto_alert/features/notifications/data/repositories/notifications_repository_impl.dart';
import 'package:crypto_alert/features/notifications/domain/repositories/notifications_repository.dart';

initNotificationsInjections() {
  // Registrar NotificationsApi utilizando NotificationsApiImpl
  sl.registerLazySingleton<NotificationsApi>(
    () => NotificationsApiImpl(sl<DioClient>()),
  );

  // Registrar NotificationsRepository utilizando NotificationsRepositoryImpl
  sl.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepositoryImpl(sl<NotificationsApi>()),
  );
}
