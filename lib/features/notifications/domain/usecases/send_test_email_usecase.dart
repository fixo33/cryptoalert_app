import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:dartz/dartz.dart';

class SendTestEmailUseCase extends UseCase<void, String> {
  final NotificationsRepository notificationsRepository;

  SendTestEmailUseCase({required this.notificationsRepository});

  @override
  Future<Either<Failure, void>> call(String email) async {
    return await notificationsRepository.sendTestEmail(email);
  }
}
