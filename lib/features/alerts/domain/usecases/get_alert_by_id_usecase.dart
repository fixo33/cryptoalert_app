import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:dartz/dartz.dart';

class GetAlertByIdUseCase implements UseCase<Alert, String> {
  final AbstractAlertRepository alertRepository;

  GetAlertByIdUseCase(this.alertRepository);

  @override
  Future<Either<Failure, Alert>> call(String params) async {
    return await alertRepository.getAlertById(params);
  }
}
