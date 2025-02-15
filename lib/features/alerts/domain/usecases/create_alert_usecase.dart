import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:dartz/dartz.dart';

class CreateAlertUseCase implements UseCase<void, Alert> {
  final AbstractAlertRepository alertRepository;

  CreateAlertUseCase(this.alertRepository);

  @override
  Future<Either<Failure, void>> call(Alert params) async {
    return await alertRepository.createAlert(params);
  }
}
