import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/model/subscription.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/subscriptions/domain/repositories/subscription_repository.dart';
import 'package:dartz/dartz.dart';

class CreateSubscriptionUseCase
    implements UseCase<Subscription, Map<String, dynamic>> {
  final SubscriptionRepository repository;

  CreateSubscriptionUseCase(this.repository);

  @override
  Future<Either<Failure, Subscription>> call(
      Map<String, dynamic> params) async {
    return await repository.createSubscription(params);
  }
}
