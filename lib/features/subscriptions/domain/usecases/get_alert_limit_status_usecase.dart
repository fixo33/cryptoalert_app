import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/repositories/subscription_repository.dart';
import 'package:tradevigil/features/subscriptions/domain/model/alert_limit_status_dto.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:dartz/dartz.dart';

class GetAlertLimitStatusUseCase
    implements UseCase<AlertLimitStatusDto, NoParams> {
  final SubscriptionRepository repository;

  GetAlertLimitStatusUseCase(this.repository);

  @override
  Future<Either<Failure, AlertLimitStatusDto>> call(NoParams params) async {
    return await repository.getAlertLimitStatus();
  }
}
