import 'package:crypto_alert/features/plans/domain/model/plan.dart';
import 'package:crypto_alert/features/subscriptions/domain/model/current_subscription_dto.dart';
import 'package:equatable/equatable.dart';

abstract class PlansState extends Equatable {
  const PlansState();

  @override
  List<Object?> get props => [];
}

class PlansInitial extends PlansState {}

class PlansLoading extends PlansState {}

class PlansLoaded extends PlansState {
  final List<Plan> plans;
  final CurrentSubscriptionDto?
      currentSubscription; // null => usuario no logueado o sin suscripción
  final String? message; // mensaje opcional de éxito o error

  const PlansLoaded(
    this.plans, {
    this.currentSubscription,
    this.message,
  });

  @override
  List<Object?> get props => [plans, currentSubscription, message];
}

class PlansError extends PlansState {
  final String message;

  const PlansError(this.message);

  @override
  List<Object> get props => [message];
}
