import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:crypto_alert/features/subscriptions/domain/model/subscription.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/subscriptions/domain/repositories/subscription_repository.dart';
import 'package:dartz/dartz.dart';

class ChangePlanParams {
  final String? userId;
  final String newPlanId;
  final String pricingId;
  final String paymentMethod;

  ChangePlanParams({
    this.userId,
    required this.newPlanId,
    required this.pricingId,
    required this.paymentMethod,
  });
}

class ChangePlanUseCase implements UseCase<Subscription, ChangePlanParams> {
  final SubscriptionRepository repository;

  ChangePlanUseCase(this.repository);

  @override
  Future<Either<Failure, Subscription>> call(ChangePlanParams params) async {
    return await repository.changePlan(
      params.userId,
      params.newPlanId,
      params.pricingId,
      params.paymentMethod,
    );
  }
}
