import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/subscriptions/domain/model/subscription.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/subscriptions/domain/repositories/subscription_repository.dart';
import 'package:dartz/dartz.dart';

class RenewSubscriptionUseCase implements UseCase<Subscription, String> {
  final SubscriptionRepository repository;

  RenewSubscriptionUseCase(this.repository);

  @override
  Future<Either<Failure, Subscription>> call(String userId) async {
    return await repository.renewSubscription(userId);
  }
}
