import 'package:crypto_alert/features/subscriptions/domain/model/subscription.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:dartz/dartz.dart';

abstract class SubscriptionRepository {
  Future<Either<Failure, Subscription>> createSubscription(
      Map<String, dynamic> dto);
  Future<Either<Failure, Subscription>> renewSubscription(String userId);
  Future<Either<Failure, Subscription>> changePlan(
      String? userId, String newPlanId, String pricingId, String paymentMethod);
  Future<Either<Failure, CurrentSubscriptionDto>> getCurrentSubscription();
}
