import 'package:crypto_alert/core/network/error/exceptions.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/notifications/data/data_sources/notifications_api.dart';
import 'package:crypto_alert/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsApi _notificationsApi;

  NotificationsRepositoryImpl(this._notificationsApi);

  @override
  Future<Either<Failure, void>> sendTestEmail(String email) async {
    try {
      await _notificationsApi.sendTestEmail(email);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }

  // Nueva implementación para enviar notificación push de prueba
  @override
  Future<Either<Failure, void>> sendTestPushNotification() async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) {
        return Left(
            ServerFailure('No se pudo obtener el token de Firebase', null));
      }
      final response = await _notificationsApi.sendTestPushNotification(token);
      if (response['success'] == true) {
        return const Right(null);
      } else {
        return Left(ServerFailure(response['message'] as String, null));
      }
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }
}
