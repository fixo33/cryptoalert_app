import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/subscriptions/domain/model/subscription.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/subscriptions/domain/repositories/subscription_repository.dart';
import 'package:dartz/dartz.dart';

class ChangePlanParams {
  final String? userId;
  final String newPlanId;
  final String pricingId;
  final String paymentMethod;
  final String purchaseToken;

  ChangePlanParams({
    this.userId,
    required this.newPlanId,
    required this.pricingId,
    required this.paymentMethod,
    required this.purchaseToken,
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
      params.purchaseToken,
    );
  }
}
