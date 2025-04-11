abstract class PlansEvent {}

class LoadPlans extends PlansEvent {}

class ChangePlan extends PlansEvent {
  final String newPlanId;
  final String pricingId;
  final String paymentMethod;

  ChangePlan({
    required this.newPlanId,
    required this.pricingId,
    required this.paymentMethod,
  });
}

class BuySubscription extends PlansEvent {
  final String productId;
  final String planId;

  BuySubscription({
    required this.productId,
    required this.planId,
  });
}
