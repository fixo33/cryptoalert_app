import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:tradevigil/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

class ChangeAlertActiveStatusUseCase implements UseCase<Alert, ChangeAlertActiveStatusParams> {
  final AbstractAlertRepository alertRepository;

  ChangeAlertActiveStatusUseCase(this.alertRepository);

  @override
  Future<Either<Failure, Alert>> call(ChangeAlertActiveStatusParams params) async {
    return await alertRepository.changeAlertActiveStatus(params.id, params.active);
  }
}

class ChangeAlertActiveStatusParams extends Equatable {
  final String id;
  final bool active;

  const ChangeAlertActiveStatusParams({
    required this.id,
    required this.active,
  });

  @override
  List<Object> get props => [id, active];
} 