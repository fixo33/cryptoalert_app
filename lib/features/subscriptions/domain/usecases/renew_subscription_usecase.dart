import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/model/subscription.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/subscriptions/domain/repositories/subscription_repository.dart';
import 'package:dartz/dartz.dart';

class RenewSubscriptionUseCase implements UseCase<Subscription, String> {
  final SubscriptionRepository repository;

  RenewSubscriptionUseCase(this.repository);

  @override
  Future<Either<Failure, Subscription>> call(String userId) async {
    return await repository.renewSubscription(userId);
  }
}
