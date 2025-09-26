import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_history_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/delete_analysis_usecase.dart';

part 'analysis_history_event.dart';
part 'analysis_history_state.dart';

class AnalysisHistoryBloc extends Bloc<AnalysisHistoryEvent, AnalysisHistoryState> {
  final GetAnalysisHistoryUseCase getHistoryUseCase;
  final DeleteAnalysisUseCase deleteAnalysisUseCase;

  AnalysisHistoryBloc({
    required this.getHistoryUseCase,
    required this.deleteAnalysisUseCase,
  }) : super(const AnalysisHistoryInitial()) {

    on<LoadAnalysisHistoryEvent>(_onLoadAnalysisHistory);
    on<RefreshAnalysisHistoryEvent>(_onRefreshAnalysisHistory);
    on<DeleteAnalysisEvent>(_onDeleteAnalysis);
  }

  Future<void> _onLoadAnalysisHistory(
    LoadAnalysisHistoryEvent event,
    Emitter<AnalysisHistoryState> emit,
  ) async {
    if (event.refresh || state is AnalysisHistoryInitial) {
      emit(const AnalysisHistoryLoading());
    }

    final result = await getHistoryUseCase(GetHistoryParams(
      page: event.page,
      limit: event.limit,
      title: event.title,
      dateFrom: event.dateFrom,
      dateTo: event.dateTo,
      type: event.type,
      status: event.status,
    ));

    result.fold(
      (failure) => emit(AnalysisHistoryError(failure.firstMessage)),
      (analyses) {
        final hasReachedMax = analyses.length < event.limit;

        if (state is AnalysisHistoryLoaded && event.page > 1) {
          final currentState = state as AnalysisHistoryLoaded;
          final updatedAnalyses = List.of(currentState.analyses)..addAll(analyses);
          emit(AnalysisHistoryLoaded(
            analyses: updatedAnalyses,
            hasReachedMax: hasReachedMax,
            currentPage: event.page,
          ));
        } else {
          emit(AnalysisHistoryLoaded(
            analyses: analyses,
            hasReachedMax: hasReachedMax,
            currentPage: event.page,
          ));
        }
      },
    );
  }

  Future<void> _onRefreshAnalysisHistory(
    RefreshAnalysisHistoryEvent event,
    Emitter<AnalysisHistoryState> emit,
  ) async {
    if (state is AnalysisHistoryLoaded) {
      final currentState = state as AnalysisHistoryLoaded;
      emit(AnalysisHistoryRefreshing(currentState.analyses));
    }

    add(const LoadAnalysisHistoryEvent(refresh: true));
  }

  Future<void> _onDeleteAnalysis(
    DeleteAnalysisEvent event,
    Emitter<AnalysisHistoryState> emit,
  ) async {
    final result = await deleteAnalysisUseCase(DeleteAnalysisParams(id: event.id));

    result.fold(
      (failure) => emit(AnalysisHistoryError(failure.firstMessage)),
      (_) {
        if (state is AnalysisHistoryLoaded) {
          final currentState = state as AnalysisHistoryLoaded;
          final updatedAnalyses = currentState.analyses
              .where((analysis) => analysis.id != event.id)
              .toList();

          emit(currentState.copyWith(analyses: updatedAnalyses));
        }
        emit(AnalysisDeletedSuccess(event.id));
      },
    );
  }
}