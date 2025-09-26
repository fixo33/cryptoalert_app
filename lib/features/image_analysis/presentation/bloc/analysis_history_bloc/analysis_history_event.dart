part of 'analysis_history_bloc.dart';

abstract class AnalysisHistoryEvent extends Equatable {
  const AnalysisHistoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadAnalysisHistoryEvent extends AnalysisHistoryEvent {
  final int page;
  final int limit;
  final String? title;
  final String? dateFrom;
  final String? dateTo;
  final String? type;
  final String? status;
  final bool refresh;

  const LoadAnalysisHistoryEvent({
    this.page = 1,
    this.limit = 20,
    this.title,
    this.dateFrom,
    this.dateTo,
    this.type,
    this.status,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [page, limit, title, dateFrom, dateTo, type, status, refresh];
}

class RefreshAnalysisHistoryEvent extends AnalysisHistoryEvent {
  const RefreshAnalysisHistoryEvent();
}

class DeleteAnalysisEvent extends AnalysisHistoryEvent {
  final String id;

  const DeleteAnalysisEvent(this.id);

  @override
  List<Object> get props => [id];
}