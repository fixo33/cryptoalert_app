import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/features/alert_history/domain/usecases/get_alert_history_paginated_usecase.dart';
import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_event.dart';
import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_state.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

class AlertHistoryBloc extends Bloc<AlertHistoryEvent, AlertHistoryState> {
  final GetAlertHistoryPaginatedUseCase getAlertHistoryPaginatedUseCase;
  final int limit = 10;

  AlertHistoryBloc({
    required this.getAlertHistoryPaginatedUseCase,
  }) : super(AlertHistoryInitial()) {
    on<FetchAlertHistory>(_onFetchAlertHistory);
    on<RefreshAlertHistory>(_onRefreshAlertHistory);
    on<LoadMoreAlertHistory>(_onLoadMoreAlertHistory);
  }

  Future<void> _onFetchAlertHistory(
      FetchAlertHistory event, Emitter<AlertHistoryState> emit) async {
    emit(AlertHistoryLoading());
    final params = PaginationQueryDto(
      page: 1,
      limit: limit,
      sortBy: event.sortBy,
      direction: event.direction,
    );
    final failureOrResponse = await getAlertHistoryPaginatedUseCase(params);
    failureOrResponse.fold(
      (failure) => emit(AlertHistoryError(failure.errorMessage)),
      (pageListResponse) {
        final alerts = pageListResponse.data;
        final totalPages = pageListResponse.totalPages;
        emit(AlertHistoryLoaded(
          alerts: alerts,
          currentPage: params.page,
          hasReachedMax: params.page >= totalPages,
        ));
      },
    );
  }

  Future<void> _onRefreshAlertHistory(
      RefreshAlertHistory event, Emitter<AlertHistoryState> emit) async {
    final params = PaginationQueryDto(
      page: 1,
      limit: limit,
      sortBy: event.sortBy,
      direction: event.direction,
    );
    final failureOrResponse = await getAlertHistoryPaginatedUseCase(params);
    failureOrResponse.fold(
      (failure) => emit(AlertHistoryError(failure.errorMessage)),
      (pageListResponse) {
        final alerts = pageListResponse.data;
        final totalPages = pageListResponse.totalPages;
        emit(AlertHistoryLoaded(
          alerts: alerts,
          currentPage: params.page,
          hasReachedMax: params.page >= totalPages,
        ));
      },
    );
  }

  Future<void> _onLoadMoreAlertHistory(
      LoadMoreAlertHistory event, Emitter<AlertHistoryState> emit) async {
    final currentState = state;
    if (currentState is AlertHistoryLoaded && !currentState.hasReachedMax) {
      final nextPage = event.page;
      final params = PaginationQueryDto(
        page: nextPage,
        limit: limit,
        sortBy: event.sortBy,
        direction: event.direction,
      );
      final failureOrResponse = await getAlertHistoryPaginatedUseCase(params);
      failureOrResponse.fold(
        (failure) => emit(AlertHistoryError(failure.errorMessage)),
        (pageListResponse) {
          final alerts = pageListResponse.data;
          final totalPages = pageListResponse.totalPages;
          emit(AlertHistoryLoaded(
            alerts: currentState.alerts + alerts,
            currentPage: nextPage,
            hasReachedMax: nextPage >= totalPages,
          ));
        },
      );
    }
  }
}
