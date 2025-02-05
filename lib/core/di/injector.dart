// lib/core/di/injector.dart
import 'package:crypto_alert/domain/repositories/auth_repository.dart';
import 'package:crypto_alert/data/repositories/impl/auth_repository_impl.dart';
import 'package:get_it/get_it.dart';
import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/domain/repositories/plan_repository.dart';
import 'package:crypto_alert/data/repositories/impl/plan_repository_impl.dart';
import 'package:crypto_alert/domain/repositories/alert_repository.dart';
import 'package:crypto_alert/data/repositories/impl/alert_repository_impl.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // Registra DioClient como singleton
  getIt.registerSingleton<DioClient>(DioClient());
  
  // Registra el repositorio bajo su interfaz
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(getIt<DioClient>()),
  );
  
  // Registra el repositorio de planes bajo su interfaz
  getIt.registerSingleton<PlanRepository>(
    PlanRepositoryImpl(getIt<DioClient>()),
  );
  
  // Registra el repositorio de alertas bajo su interfaz
  getIt.registerSingleton<AlertRepository>(
    AlertRepositoryImpl(getIt<DioClient>()),
  );
  
  // Agrega más registros según necesites
}