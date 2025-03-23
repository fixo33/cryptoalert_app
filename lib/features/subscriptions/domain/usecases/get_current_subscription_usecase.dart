import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/subscriptions/domain/repositories/subscription_repository.dart';
import 'package:dartz/dartz.dart';

class GetCurrentSubscriptionUseCase
    implements UseCase<CurrentSubscriptionDto, NoParams> {
  final SubscriptionRepository repository;

  GetCurrentSubscriptionUseCase(this.repository);

  @override
  Future<Either<Failure, CurrentSubscriptionDto>> call(NoParams params) async {
    return await repository.getCurrentSubscription();
  }
}
