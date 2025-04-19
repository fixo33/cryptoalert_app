import 'package:tradevigil/features/subscriptions/domain/model/subscription.dart';
import 'package:tradevigil/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:tradevigil/features/subscriptions/domain/model/alert_limit_status_dto.dart';

abstract class AbstractSubscriptionApi {
  Future<Subscription> createSubscription(Map<String, dynamic> dto);
  Future<Subscription> renewSubscription(String userId);
  Future<Subscription> changePlan(String? userId, String newPlanId,
      String pricingId, String paymentMethod, String purchaseToken);
  Future<CurrentSubscriptionDto> getCurrentSubscription();
  Future<AlertLimitStatusDto> getAlertLimitStatus();
}
