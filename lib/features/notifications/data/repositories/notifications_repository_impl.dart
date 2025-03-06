import 'package:crypto_alert/core/network/error/exceptions.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/notifications/data/data_sources/notifications_api.dart';
import 'package:crypto_alert/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:dartz/dartz.dart';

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
}
