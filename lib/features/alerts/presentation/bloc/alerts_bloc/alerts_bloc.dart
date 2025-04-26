import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/alerts/domain/usecases/change_alert_active_status_usecase.dart';
import 'package:tradevigil/features/alerts/domain/usecases/create_alert_usecase.dart';
import 'package:tradevigil/features/alerts/domain/usecases/delete_alert_usecase.dart';
import 'package:tradevigil/features/alerts/domain/usecases/get_all_alerts_usecase.dart';
import 'package:tradevigil/features/alerts/domain/usecases/update_alert_usecase.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_event.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AlertsBloc extends Bloc<AlertsEvent, AlertsState> {
  final CreateAlertUseCase createAlertUseCase;
  final GetAllAlertsUseCase getAllAlertsUseCase;
  final DeleteAlertUseCase deleteAlertUseCase;
  final UpdateAlertUseCase updateAlertUseCase;
  final ChangeAlertActiveStatusUseCase changeAlertActiveStatusUseCase;

  AlertsBloc({
    required this.createAlertUseCase,
    required this.getAllAlertsUseCase,
    required this.deleteAlertUseCase,
    required this.updateAlertUseCase,
    required this.changeAlertActiveStatusUseCase,
  }) : super(AlertsInitial()) {
    on<LoadAlerts>(_onLoadAlerts);
    on<CreateAlert>(_onCreateAlert);
    on<UpdateAlert>(_onUpdateAlert);
    on<DeleteAlert>(_onDeleteAlert);
    on<ChangeAlertActiveStatus>(_onChangeAlertActiveStatus);
  }

  Future<void> _onLoadAlerts(
      LoadAlerts event, Emitter<AlertsState> emit) async {
    emit(AlertsLoading());
    final failureOrAlerts = await getAllAlertsUseCase(NoParams());
    failureOrAlerts.fold(
      (failure) => emit(AlertsError(failure.errorMessage)),
      (alerts) => emit(AlertsLoaded(alerts)),
    );
  }

  Future<void> _onCreateAlert(
      CreateAlert event, Emitter<AlertsState> emit) async {
    emit(AlertSavingLoading());
    final failureOrVoid = await createAlertUseCase(event.alert);
    failureOrVoid.fold(
      (failure) => emit(AlertSavingFailure(failure.firstMessage)),
      (_) {
        emit(AlertCreated());
        add(LoadAlerts()); // Recargar la lista de alertas
      },
    );
  }

  Future<void> _onUpdateAlert(
      UpdateAlert event, Emitter<AlertsState> emit) async {
    emit(AlertSavingLoading());
    final failureOrVoid = await updateAlertUseCase(
        UpdateAlertParams(id: event.id, alert: event.alert));
    failureOrVoid.fold(
      (failure) => emit(AlertSavingFailure(failure.firstMessage)),
      (_) {
        emit(AlertUpdated());
        add(LoadAlerts()); // Recargar la lista de alertas
      },
    );
  }

  Future<void> _onDeleteAlert(
      DeleteAlert event, Emitter<AlertsState> emit) async {
    emit(AlertSavingLoading());
    final failureOrVoid = await deleteAlertUseCase(event.id);
    failureOrVoid.fold(
      (failure) => emit(AlertSavingFailure(failure.errorMessage)),
      (_) => emit(AlertDeleted()),
    );
  }

  Future<void> _onChangeAlertActiveStatus(
    ChangeAlertActiveStatus event,
    Emitter<AlertsState> emit,
  ) async {
    emit(AlertSavingLoading());
    final result = await changeAlertActiveStatusUseCase(
      ChangeAlertActiveStatusParams(
        id: event.id,
        active: event.active,
      ),
    );
    result.fold(
      (failure) => emit(AlertSavingFailure(failure.errorMessage)),
      (alert) {
        emit(AlertActiveStatusChanged(alert));
        add(LoadAlerts()); // Recargar la lista de alertas
      },
    );
  }
}
