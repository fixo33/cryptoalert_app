import 'package:crypto_alert/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';

class SendTestPushNotificationUseCase implements UseCase<void, NoParams> {
  final NotificationsRepository repository;

  SendTestPushNotificationUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await repository.sendTestPushNotification();
  }
}
