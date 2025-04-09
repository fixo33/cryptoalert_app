import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:tradevigil/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:dartz/dartz.dart';

class GetAllAlertsUseCase implements UseCase<List<Alert>, NoParams> {
  final AbstractAlertRepository alertRepository;

  GetAllAlertsUseCase(this.alertRepository);

  @override
  Future<Either<Failure, List<Alert>>> call(NoParams params) async {
    return await alertRepository.getAllAlerts();
  }
}
