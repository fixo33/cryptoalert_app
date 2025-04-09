import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:dartz/dartz.dart';

class DeleteAlertUseCase implements UseCase<void, String> {
  final AbstractAlertRepository alertRepository;

  DeleteAlertUseCase(this.alertRepository);

  @override
  Future<Either<Failure, void>> call(String params) async {
    return await alertRepository.deleteAlert(params);
  }
}
