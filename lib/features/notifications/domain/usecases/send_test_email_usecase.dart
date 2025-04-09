import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:dartz/dartz.dart';

class SendTestEmailUseCase extends UseCase<void, String> {
  final NotificationsRepository notificationsRepository;

  SendTestEmailUseCase({required this.notificationsRepository});

  @override
  Future<Either<Failure, void>> call(String email) async {
    return await notificationsRepository.sendTestEmail(email);
  }
}
