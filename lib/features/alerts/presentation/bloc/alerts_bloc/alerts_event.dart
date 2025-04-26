import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:equatable/equatable.dart';

abstract class AlertsEvent extends Equatable {
  const AlertsEvent();

  @override
  List<Object> get props => [];
}

class LoadAlerts extends AlertsEvent {}

class CreateAlert extends AlertsEvent {
  final Alert alert;

  const CreateAlert(this.alert);

  @override
  List<Object> get props => [alert];
}

class UpdateAlert extends AlertsEvent {
  final String id;
  final Alert alert;

  const UpdateAlert({required this.id, required this.alert});

  @override
  List<Object> get props => [id, alert];
}

class DeleteAlert extends AlertsEvent {
  final String id;

  const DeleteAlert(this.id);

  @override
  List<Object> get props => [id];
}

class ChangeAlertActiveStatus extends AlertsEvent {
  final String id;
  final bool active;

  const ChangeAlertActiveStatus({required this.id, required this.active});

  @override
  List<Object> get props => [id, active];
}
