import 'package:equatable/equatable.dart';

abstract class ActiveAlertsEvent extends Equatable {
  const ActiveAlertsEvent();
  @override
  List<Object> get props => [];
}

class LoadActiveAlerts extends ActiveAlertsEvent {
  final String sortBy;
  final String direction;
  const LoadActiveAlerts({this.sortBy = 'createdAt', this.direction = 'desc'});
  @override
  List<Object> get props => [sortBy, direction];
}

class RefreshActiveAlerts extends ActiveAlertsEvent {
  final String sortBy;
  final String direction;
  const RefreshActiveAlerts(
      {this.sortBy = 'createdAt', this.direction = 'desc'});
  @override
  List<Object> get props => [sortBy, direction];
}

class LoadMoreActiveAlerts extends ActiveAlertsEvent {
  final int page;
  final String sortBy;
  final String direction;
  const LoadMoreActiveAlerts({
    required this.page,
    this.sortBy = 'createdAt',
    this.direction = 'desc',
  });
  @override
  List<Object> get props => [page, sortBy, direction];
}
