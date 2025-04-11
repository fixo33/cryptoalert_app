import 'package:tradevigil/features/plans/domain/model/plan.dart';
import 'package:tradevigil/features/subscriptions/domain/model/current_subscription_dto.dart';

abstract class PlansState {}

class PlansInitial extends PlansState {}

class PlansLoading extends PlansState {}

class PlansLoaded extends PlansState {
  final List<Plan> plans;
  final CurrentSubscriptionDto? currentSubscription;
  final String? message;
  final bool isProcessing;
  final bool isProcessingPurchase;

  PlansLoaded(
    this.plans, {
    this.currentSubscription,
    this.message,
    this.isProcessing = false,
    this.isProcessingPurchase = false,
  });
}

class PlansError extends PlansState {
  final String message;

  PlansError(this.message);
}
