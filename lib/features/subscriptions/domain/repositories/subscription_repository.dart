import 'package:tradevigil/features/subscriptions/domain/model/subscription.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:tradevigil/features/subscriptions/domain/model/alert_limit_status_dto.dart';
import 'package:dartz/dartz.dart';

abstract class SubscriptionRepository {
  Future<Either<Failure, Subscription>> createSubscription(
      Map<String, dynamic> dto);
  Future<Either<Failure, Subscription>> renewSubscription(String userId);
  Future<Either<Failure, Subscription>> changePlan(
      String? userId,
      String newPlanId,
      String pricingId,
      String paymentMethod,
      String purchaseToken);
  Future<Either<Failure, CurrentSubscriptionDto>> getCurrentSubscription();
  Future<Either<Failure, AlertLimitStatusDto>> getAlertLimitStatus();
}
