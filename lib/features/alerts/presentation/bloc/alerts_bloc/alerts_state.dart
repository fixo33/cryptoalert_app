import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:equatable/equatable.dart';

abstract class AlertsState extends Equatable {
  const AlertsState();

  @override
  List<Object> get props => [];
}

class AlertsInitial extends AlertsState {}

class AlertsLoading extends AlertsState {}

class AlertsLoaded extends AlertsState {
  final List<Alert> alerts;

  const AlertsLoaded(this.alerts);

  @override
  List<Object> get props => [alerts];
}

class AlertsError extends AlertsState {
  final String message;

  const AlertsError(this.message);

  @override
  List<Object> get props => [message];
}

class AlertCreated extends AlertsState {}

class AlertUpdated extends AlertsState {}

class AlertDeleted extends AlertsState {}

class AlertSavingLoading extends AlertsState {}

class AlertSavingFailure extends AlertsState {
  final String message;

  const AlertSavingFailure(this.message);

  @override
  List<Object> get props => [message];
}
