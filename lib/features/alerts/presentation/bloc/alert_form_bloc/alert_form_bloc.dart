import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alerts_bloc/alerts_event.dart';
import 'package:crypto_alert/core/di/injector.dart';

part 'alert_form_event.dart';
part 'alert_form_state.dart';

class AlertFormBloc extends Bloc<AlertFormEvent, AlertFormState> {
  AlertFormBloc() : super(AlertFormInitial()) {
    on<AlertInitialEvent>(_onInitialize);
    on<BrokerChangedEvent>(_onBrokerChanged);
    on<SymbolChangedEvent>(_onSymbolChanged);
    on<AlertTypeChangedEvent>(_onAlertTypeChanged);
    on<VolumeChangedEvent>(_onVolumeChanged);
    on<ConditionChangedEvent>(_onConditionChanged);
    on<ActivationChangedEvent>(_onActivationChanged);
    on<IntervalChangedEvent>(_onIntervalChanged);
    on<NotificationsChangedEvent>(_onNotificationsChanged);
    on<LoadAlertToEditEvent>(_onLoadAlertToEdit); // NUEVO EVENTO
    on<SaveAlertFormEvent>(_onSaveAlert);
    on<ClearErrorMessageEvent>(_onClearErrorMessage);
  }

  void _onInitialize(AlertInitialEvent event, Emitter<AlertFormState> emit) {
    if (state is AlertFormInitial) {
      // Solo inicializa si es el estado inicial
      emit(state.copyWith(
        selectedBroker: 'Binance',
        selectedSymbol: 'BTCUSD',
        selectedType: AlertType.PRICE,
        selectedVolume: '5x',
        selectedActivation: 'Once',
        selectedNotifications: [NotificationType.PUSH],
        conditionValueController: TextEditingController(),
        conditionValue2Controller: TextEditingController(),
        indicatorValueController: TextEditingController(),
        selectedCondition: null,
      ));
    }
  }

  void _onBrokerChanged(
      BrokerChangedEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(selectedBroker: event.broker));
  }

  void _onSymbolChanged(
      SymbolChangedEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(selectedSymbol: event.symbol));
  }

  void _onAlertTypeChanged(
      AlertTypeChangedEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(selectedType: event.alertType));
  }

  void _onVolumeChanged(
      VolumeChangedEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(selectedVolume: event.volume));
  }

  void _onConditionChanged(
      ConditionChangedEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(selectedCondition: event.condition));
  }

  void _onActivationChanged(
      ActivationChangedEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(selectedActivation: event.activation));
  }

  void _onIntervalChanged(
      IntervalChangedEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(selectedInterval: event.interval));
  }

  void _onNotificationsChanged(
      NotificationsChangedEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(selectedNotifications: event.notifications));
  }

  void _onLoadAlertToEdit(
      LoadAlertToEditEvent event, Emitter<AlertFormState> emit) {
    final alert = event.alert;
    // Cargar valores de alert en el estado
    emit(state.copyWith(
      editingAlertId: alert.id,
      selectedBroker: alert.brokerName,
      selectedSymbol: alert.symbol,
      selectedType: alert.alertType,
      selectedNotifications: alert.notifications,
      // Se deben mapear los demás campos según la estructura de Alert
      selectedInterval: alert.interval,
      selectedVolume: alert.volumeMultiplier,
      // Inicializar controladores si es necesario
      conditionValueController:
          TextEditingController(text: alert.conditionValue?.toString() ?? ''),
      conditionValue2Controller:
          TextEditingController(text: alert.conditionValue2?.toString() ?? ''),
      indicatorValueController:
          TextEditingController(text: alert.indicatorValue?.toString() ?? ''),
      // Suponiendo que alert.alertCondition corresponde a selectedCondition
      selectedCondition: alert.alertCondition,
    ));
  }

  void _onSaveAlert(SaveAlertFormEvent event, Emitter<AlertFormState> emit) {
    final currentState = state;
    // Validaciones obligatorias siempre
    if (currentState.selectedBroker.trim().isEmpty ||
        currentState.selectedSymbol.trim().isEmpty ||
        currentState.selectedType == null ||
        currentState.selectedActivation == null ||
        currentState.selectedInterval == null) {
      emit(state.copyWith(
          errorMessage: "Complete todos los campos obligatorios."));
      return;
    }
    if (currentState.selectedNotifications.isEmpty) {
      emit(state.copyWith(
          errorMessage: "Seleccione al menos una notificación."));
      return;
    }

    // Validaciones condicionales para tipos que requieren condición y valor
    final typesRequireCondition = [
      AlertType.PRICE,
      AlertType.PERCENTAGE,
      AlertType.RSI,
      AlertType.EMA,
    ];
    if (typesRequireCondition.contains(currentState.selectedType)) {
      if (currentState.selectedCondition == null) {
        emit(
            state.copyWith(errorMessage: "El campo condición es obligatorio."));
        return;
      }
      if (currentState.conditionValueController?.text.trim().isEmpty ?? true) {
        emit(state.copyWith(
            errorMessage: "El campo valor de condición es obligatorio."));
        return;
      }
    }

    // ...existing validations o reset de errorMessage si es necesario...

    final alert = Alert(
      id: currentState.editingAlertId,
      userId: 'currentUser',
      alertType: currentState.selectedType ?? AlertType.PRICE,
      notifications: currentState.selectedNotifications,
      brokerName: currentState.selectedBroker,
      symbol: currentState.selectedSymbol,
      alertCondition:
          currentState.selectedCondition!, // Ajustar según necesidad
      indicatorValue:
          double.tryParse(currentState.indicatorValueController?.text ?? '0'),
      conditionValue:
          double.tryParse(currentState.conditionValueController?.text ?? '0'),
      conditionValue2:
          double.tryParse(currentState.conditionValue2Controller?.text ?? '0'),
      interval: currentState.selectedInterval,
      volumeMultiplier: currentState.selectedVolume,
      cooldown: null,
      note: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      userCreated: null,
      userUpdated: null,
    );
    // Si editingAlertId existe, actualizamos; sino, creamos
    if (currentState.editingAlertId != null) {
      sl<AlertsBloc>()
          .add(UpdateAlert(id: currentState.editingAlertId!, alert: alert));
    } else {
      sl<AlertsBloc>().add(CreateAlert(alert));
    }
  }

  void _onClearErrorMessage(
      ClearErrorMessageEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(errorMessage: ''));
  }

  @override
  Future<void> close() async {
    // Limpiar contenido para dejarlo como al inicio
    return super.close();
  }
}
