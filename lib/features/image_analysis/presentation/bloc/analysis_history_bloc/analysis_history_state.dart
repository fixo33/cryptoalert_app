part of 'analysis_history_bloc.dart';

abstract class AnalysisHistoryState extends Equatable {
  const AnalysisHistoryState();

  @override
  List<Object> get props => [];
}

class AnalysisHistoryInitial extends AnalysisHistoryState {
  const AnalysisHistoryInitial();
}

class AnalysisHistoryLoading extends AnalysisHistoryState {
  const AnalysisHistoryLoading();
}

class AnalysisHistoryRefreshing extends AnalysisHistoryState {
  final List<ChartAnalysis> currentAnalyses;

  const AnalysisHistoryRefreshing(this.currentAnalyses);

  @override
  List<Object> get props => [currentAnalyses];
}

class AnalysisHistoryLoaded extends AnalysisHistoryState {
  final List<ChartAnalysis> analyses;
  final bool hasReachedMax;
  final int currentPage;

  const AnalysisHistoryLoaded({
    required this.analyses,
    required this.hasReachedMax,
    required this.currentPage,
  });

  @override
  List<Object> get props => [analyses, hasReachedMax, currentPage];

  AnalysisHistoryLoaded copyWith({
    List<ChartAnalysis>? analyses,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return AnalysisHistoryLoaded(
      analyses: analyses ?? this.analyses,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

class AnalysisHistoryError extends AnalysisHistoryState {
  final String message;

  const AnalysisHistoryError(this.message);

  @override
  List<Object> get props => [message];
}

class AnalysisDeletedSuccess extends AnalysisHistoryState {
  final String deletedId;

  const AnalysisDeletedSuccess(this.deletedId);

  @override
  List<Object> get props => [deletedId];
}