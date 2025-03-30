import 'package:bloc/bloc.dart';
import 'package:crypto_alert/features/alerts/domain/usecases/get_user_history_alerts_paginated_usecase.dart';
import 'package:crypto_alert/shared/domain/models/data_request_params.dart';
import 'history_alerts_event.dart';
import 'history_alerts_state.dart';

class HistoryAlertsBloc extends Bloc<HistoryAlertsEvent, HistoryAlertsState> {
  final GetUserHistoryAlertsPaginatedUseCase
      getUserHistoryAlertsPaginatedUseCase;
  final int limit = 10;

  HistoryAlertsBloc({
    required this.getUserHistoryAlertsPaginatedUseCase,
  }) : super(HistoryAlertsInitial()) {
    on<LoadHistoryAlerts>(_onLoadHistoryAlerts);
    on<RefreshHistoryAlerts>(_onRefreshHistoryAlerts);
    on<LoadMoreHistoryAlerts>(_onLoadMoreHistoryAlerts);
  }

  Future<void> _onLoadHistoryAlerts(
      LoadHistoryAlerts event, Emitter<HistoryAlertsState> emit) async {
    emit(HistoryAlertsLoading());
    final params = PaginationQueryDto(page: 1, limit: limit);
    final failureOrResponse =
        await getUserHistoryAlertsPaginatedUseCase(params);
    failureOrResponse.fold(
      (failure) => emit(HistoryAlertsError(failure.errorMessage)),
      (pageListResponse) {
        final alerts = pageListResponse.data;
        final totalPages = pageListResponse.totalPages;
        emit(HistoryAlertsLoaded(
          alerts: alerts,
          currentPage: params.page,
          hasReachedMax: params.page >= totalPages,
        ));
      },
    );
  }

  Future<void> _onRefreshHistoryAlerts(
      RefreshHistoryAlerts event, Emitter<HistoryAlertsState> emit) async {
    final params = PaginationQueryDto(page: 1, limit: limit);
    final failureOrResponse =
        await getUserHistoryAlertsPaginatedUseCase(params);
    failureOrResponse.fold(
      (failure) => emit(HistoryAlertsError(failure.errorMessage)),
      (pageListResponse) {
        final alerts = pageListResponse.data;
        final totalPages = pageListResponse.totalPages;
        emit(HistoryAlertsLoaded(
          alerts: alerts,
          currentPage: params.page,
          hasReachedMax: params.page >= totalPages,
        ));
      },
    );
  }

  Future<void> _onLoadMoreHistoryAlerts(
      LoadMoreHistoryAlerts event, Emitter<HistoryAlertsState> emit) async {
    final currentState = state;
    if (currentState is HistoryAlertsLoaded && !currentState.hasReachedMax) {
      final nextPage = event.page;
      final params = PaginationQueryDto(page: nextPage, limit: limit);
      final failureOrResponse =
          await getUserHistoryAlertsPaginatedUseCase(params);
      failureOrResponse.fold(
        (failure) => emit(HistoryAlertsError(failure.errorMessage)),
        (pageListResponse) {
          final alerts = pageListResponse.data;
          final totalPages = pageListResponse.totalPages;
          emit(HistoryAlertsLoaded(
            alerts: currentState.alerts + alerts,
            currentPage: nextPage,
            hasReachedMax: nextPage >= totalPages,
          ));
        },
      );
    }
  }
}
