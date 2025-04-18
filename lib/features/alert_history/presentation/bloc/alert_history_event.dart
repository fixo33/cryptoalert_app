import 'package:equatable/equatable.dart';

abstract class AlertHistoryEvent extends Equatable {
  const AlertHistoryEvent();
  @override
  List<Object> get props => [];
}

class FetchAlertHistory extends AlertHistoryEvent {
  final String sortBy;
  final String direction;
  const FetchAlertHistory(
      {this.sortBy = 'executedAt', this.direction = 'desc'});
  @override
  List<Object> get props => [sortBy, direction];
}

class RefreshAlertHistory extends AlertHistoryEvent {
  final String sortBy;
  final String direction;
  const RefreshAlertHistory(
      {this.sortBy = 'executedAt', this.direction = 'desc'});
  @override
  List<Object> get props => [sortBy, direction];
}

class LoadMoreAlertHistory extends AlertHistoryEvent {
  final int page;
  final String sortBy;
  final String direction;
  const LoadMoreAlertHistory({
    required this.page,
    this.sortBy = 'executedAt',
    this.direction = 'desc',
  });

  @override
  List<Object> get props => [page, sortBy, direction];
}
