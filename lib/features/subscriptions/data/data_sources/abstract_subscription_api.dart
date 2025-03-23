import 'package:crypto_alert/features/subscriptions/domain/model/subscription.dart';
import 'package:crypto_alert/features/subscriptions/domain/model/current_subscription_dto.dart';

abstract class AbstractSubscriptionApi {
  Future<Subscription> createSubscription(Map<String, dynamic> dto);
  Future<Subscription> renewSubscription(String userId);
  Future<Subscription> changePlan(
      String? userId, String newPlanId, String pricingId, String paymentMethod);
  Future<CurrentSubscriptionDto> getCurrentSubscription();
}
