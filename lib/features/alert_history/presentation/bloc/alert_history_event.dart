import 'package:equatable/equatable.dart';

abstract class AlertHistoryEvent extends Equatable {
  const AlertHistoryEvent();
  @override
  List<Object> get props => [];
}

class FetchAlertHistory extends AlertHistoryEvent {}

class RefreshAlertHistory extends AlertHistoryEvent {}

class LoadMoreAlertHistory extends AlertHistoryEvent {
  final int page;
  const LoadMoreAlertHistory({required this.page});

  @override
  List<Object> get props => [page];
}
