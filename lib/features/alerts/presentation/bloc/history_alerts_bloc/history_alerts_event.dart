import 'package:equatable/equatable.dart';

abstract class HistoryAlertsEvent extends Equatable {
  const HistoryAlertsEvent();
  @override
  List<Object> get props => [];
}

class LoadHistoryAlerts extends HistoryAlertsEvent {}

class RefreshHistoryAlerts extends HistoryAlertsEvent {}

class LoadMoreHistoryAlerts extends HistoryAlertsEvent {
  final int page;
  const LoadMoreHistoryAlerts({required this.page});

  @override
  List<Object> get props => [page];
}
