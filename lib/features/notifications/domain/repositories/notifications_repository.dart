import 'package:tradevigil/core/network/error/failures.dart';
import 'package:dartz/dartz.dart';

abstract class NotificationsRepository {
  Future<Either<Failure, void>> sendTestEmail(String email);

  // Nuevo método para enviar notificación push de prueba
  Future<Either<Failure, void>> sendTestPushNotification();
}
