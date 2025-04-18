import 'package:bloc/bloc.dart';
import 'package:tradevigil/features/alerts/domain/usecases/get_user_active_alerts_paginated_usecase.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';
import 'active_alerts_event.dart';
import 'active_alerts_state.dart';

class ActiveAlertsBloc extends Bloc<ActiveAlertsEvent, ActiveAlertsState> {
  final GetUserActiveAlertsPaginatedUseCase getUserActiveAlertsPaginatedUseCase;
  final int limit = 10;

  ActiveAlertsBloc({
    required this.getUserActiveAlertsPaginatedUseCase,
  }) : super(ActiveAlertsInitial()) {
    on<LoadActiveAlerts>(_onLoadActiveAlerts);
    on<RefreshActiveAlerts>(_onRefreshActiveAlerts);
    on<LoadMoreActiveAlerts>(_onLoadMoreActiveAlerts);
  }

  Future<void> _onLoadActiveAlerts(
      LoadActiveAlerts event, Emitter<ActiveAlertsState> emit) async {
    emit(ActiveAlertsLoading());
    final params = PaginationQueryDto(
      page: 1,
      limit: limit,
      sortBy: event.sortBy,
      direction: event.direction,
    );
    final failureOrResponse = await getUserActiveAlertsPaginatedUseCase(params);
    failureOrResponse.fold(
      (failure) => emit(ActiveAlertsError(failure.errorMessage)),
      (pageListResponse) {
        final alerts = pageListResponse.data;
        final totalPages = pageListResponse.totalPages;
        emit(ActiveAlertsLoaded(
          alerts: alerts,
          currentPage: params.page,
          hasReachedMax: params.page >= totalPages,
        ));
      },
    );
  }

  Future<void> _onRefreshActiveAlerts(
      RefreshActiveAlerts event, Emitter<ActiveAlertsState> emit) async {
    final params = PaginationQueryDto(
      page: 1,
      limit: limit,
      sortBy: event.sortBy,
      direction: event.direction,
    );
    final failureOrResponse = await getUserActiveAlertsPaginatedUseCase(params);
    failureOrResponse.fold(
      (failure) => emit(ActiveAlertsError(failure.errorMessage)),
      (pageListResponse) {
        final alerts = pageListResponse.data;
        final totalPages = pageListResponse.totalPages;
        emit(ActiveAlertsLoaded(
          alerts: alerts,
          currentPage: params.page,
          hasReachedMax: params.page >= totalPages,
        ));
      },
    );
  }

  Future<void> _onLoadMoreActiveAlerts(
      LoadMoreActiveAlerts event, Emitter<ActiveAlertsState> emit) async {
    final currentState = state;
    if (currentState is ActiveAlertsLoaded && !currentState.hasReachedMax) {
      final nextPage = event.page;
      final params = PaginationQueryDto(
        page: nextPage,
        limit: limit,
        sortBy: event.sortBy,
        direction: event.direction,
      );
      final failureOrResponse =
          await getUserActiveAlertsPaginatedUseCase(params);
      failureOrResponse.fold(
        (failure) => emit(ActiveAlertsError(failure.errorMessage)),
        (pageListResponse) {
          final alerts = pageListResponse.data;
          final totalPages = pageListResponse.totalPages;
          emit(ActiveAlertsLoaded(
            alerts: currentState.alerts + alerts,
            currentPage: nextPage,
            hasReachedMax: nextPage >= totalPages,
          ));
        },
      );
    }
  }
}
