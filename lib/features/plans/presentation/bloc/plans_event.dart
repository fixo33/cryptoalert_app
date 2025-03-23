import 'package:equatable/equatable.dart';

abstract class PlansEvent extends Equatable {
  const PlansEvent();

  @override
  List<Object> get props => [];
}

class LoadPlans extends PlansEvent {}

class ChangePlan extends PlansEvent {
  final String newPlanId;
  final String pricingId;
  final String paymentMethod;

  const ChangePlan({
    required this.newPlanId,
    required this.pricingId,
    required this.paymentMethod,
  });

  @override
  List<Object> get props => [newPlanId, pricingId, paymentMethod];
}
