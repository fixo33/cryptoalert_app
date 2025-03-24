import 'package:equatable/equatable.dart';

abstract class ActiveAlertsEvent extends Equatable {
  const ActiveAlertsEvent();
  @override
  List<Object> get props => [];
}

class LoadActiveAlerts extends ActiveAlertsEvent {}

class RefreshActiveAlerts extends ActiveAlertsEvent {}

class LoadMoreActiveAlerts extends ActiveAlertsEvent {
  final int page;
  const LoadMoreActiveAlerts({required this.page});
  @override
  List<Object> get props => [page];
}
