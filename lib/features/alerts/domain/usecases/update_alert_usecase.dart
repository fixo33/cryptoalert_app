import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:dartz/dartz.dart';

class UpdateAlertUseCase implements UseCase<void, UpdateAlertParams> {
  final AbstractAlertRepository alertRepository;

  UpdateAlertUseCase(this.alertRepository);

  @override
  Future<Either<Failure, void>> call(UpdateAlertParams params) async {
    return await alertRepository.updateAlert(params.id, params.alert);
  }
}

class UpdateAlertParams {
  final String id;
  final Alert alert;

  UpdateAlertParams({required this.id, required this.alert});
}
