import 'package:tradevigil/data/models/user.dart';
import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_event.dart';
import 'package:tradevigil/core/di/injector.dart';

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
    on<LoadAlertToEditEvent>(_onLoadAlertToEdit);
    on<PersistentChangedEvent>(_onPersistentChanged);
    on<SaveAlertFormEvent>(_onSaveAlert);
    on<ClearErrorMessageEvent>(_onClearErrorMessage);
    on<ConditionValueChangedEvent>(_onConditionValueChanged);
    on<ConditionValue2ChangedEvent>(_onConditionValue2Changed);
    on<IndicatorValueChangedEvent>(_onIndicatorValueChanged);
  }

  void _onInitialize(AlertInitialEvent event, Emitter<AlertFormState> emit) {
    if (state is AlertFormInitial) {
      emit(state.copyWith(
        selectedBroker: 'binance_Spot',
        selectedSymbol: 'BTC-USDT',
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
    state.indicatorValueController?.text = '';
    state.conditionValueController?.text = '';
    state.conditionValue2Controller?.text = '';
    emit(state.copyWith(
      selectedType: event.alertType,
      inputVersion: state.inputVersion + 1, // Importante para la reconstrucción
    ));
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

  void _onPersistentChanged(
      PersistentChangedEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(persistent: event.persistent));
  }

  void _onLoadAlertToEdit(
      LoadAlertToEditEvent event, Emitter<AlertFormState> emit) {
    final alert = event.alert;
    final conditionValueController =
        TextEditingController(text: alert.conditionValue?.toString() ?? '');
    final conditionValue2Controller =
        TextEditingController(text: alert.conditionValue2?.toString() ?? '');
    final indicatorValueController =
        TextEditingController(text: alert.indicatorValue?.toString() ?? '');
    print(
        'DEBUG: conditionValueController hash: \\${conditionValueController.hashCode}, value: \\${conditionValueController.text}');
    print(
        'DEBUG: indicatorValueController hash: \\${indicatorValueController.hashCode}, value: \\${indicatorValueController.text}');
    print(
        'DEBUG: conditionValue2Controller hash: \\${conditionValue2Controller.hashCode}, value: \\${conditionValue2Controller.text}');
    emit(state.copyWith(
      editingAlertId: alert.id,
      selectedBroker: alert.brokerName,
      selectedSymbol: alert.symbol,
      selectedType: alert.alertType,
      selectedNotifications: alert.notifications,
      selectedInterval: alert.interval,
      selectedVolume: alert.volumeMultiplier,
      conditionValueController: conditionValueController,
      conditionValue2Controller: conditionValue2Controller,
      indicatorValueController: indicatorValueController,
      selectedCondition: alert.alertCondition,
      persistent: alert.persistent,
    ));
  }

  void _onSaveAlert(SaveAlertFormEvent event, Emitter<AlertFormState> emit) {
    final currentState = state;
    final validationError = _validateForm(currentState);
    if (validationError != null) {
      emit(state.copyWith(errorMessage: validationError));
      return;
    }

    final authState = sl<AuthBloc>().state;
    User currentUser = User();
    if (authState is Authenticated) {
      currentUser = authState.authResponse.user;
    }

    // Limpiar separadores de miles antes de parsear
    String clean(String? value) =>
        value?.replaceAll(RegExp(r'[^0-9\.]'), '') ?? '0';

    var alert = Alert(
      id: currentState.editingAlertId,
      userId: currentUser.id!,
      alertType: currentState.selectedType ?? AlertType.PRICE,
      notifications: currentState.selectedNotifications,
      brokerName: currentState.selectedBroker,
      symbol: currentState.selectedSymbol,
      alertCondition: currentState.selectedCondition,
      indicatorValue:
          double.tryParse(clean(currentState.indicatorValueController?.text)),
      conditionValue:
          double.tryParse(clean(currentState.conditionValueController?.text)),
      conditionValue2:
          double.tryParse(clean(currentState.conditionValue2Controller?.text)),
      interval: currentState.selectedInterval,
      volumeMultiplier: currentState.selectedVolume,
      cooldown: null,
      note: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      userCreated:
          currentState.editingAlertId == null ? currentUser.email : null,
      userUpdated:
          currentState.editingAlertId != null ? currentUser.email : null,
      persistent: currentState.persistent,
    );
    if (currentState.editingAlertId != null) {
      sl<AlertsBloc>()
          .add(UpdateAlert(id: currentState.editingAlertId!, alert: alert));
    } else {
      sl<AlertsBloc>().add(CreateAlert(alert));
    }
  }

  String? _validateForm(AlertFormState state) {
    if (state.selectedBroker.trim().isEmpty) {
      return "Selecciona un broker.";
    }
    if (state.selectedSymbol.trim().isEmpty) {
      return "Selecciona un simbolo.";
    }
    if (state.selectedType == null) {
      return "Selecciona un tipo de alerta.";
    }
    if (state.selectedActivation == null) {
      return "El campo Activación es obligatorio.";
    }
    if (state.selectedType != AlertType.PRICE &&
        state.selectedInterval == null) {
      return "Selecciona un intervalo.";
    }
    if (state.selectedNotifications.isEmpty) {
      return "Seleccione al menos una notificación.";
    }
    const typesRequireCondition = [
      AlertType.PRICE,
      AlertType.PERCENTAGE,
      AlertType.RSI,
    ];
    if (typesRequireCondition.contains(state.selectedType)) {
      if (state.selectedCondition == null) {
        return "Selecciona una condición.";
      }
      if (state.conditionValueController?.text.trim().isEmpty ?? true) {
        return "Ingresa un valor para la condición.";
      }
    }
    return null;
  }

  void _onClearErrorMessage(
      ClearErrorMessageEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(errorMessage: ''));
  }

  void _onConditionValueChanged(
      ConditionValueChangedEvent event, Emitter<AlertFormState> emit) {
    state.conditionValueController?.text = event.conditionValue;
    emit(state.copyWith(inputVersion: state.inputVersion + 1));
  }

  void _onConditionValue2Changed(
      ConditionValue2ChangedEvent event, Emitter<AlertFormState> emit) {
    state.conditionValue2Controller?.text = event.conditionvalue2;
    emit(state.copyWith(inputVersion: state.inputVersion + 1));
  }

  void _onIndicatorValueChanged(
      IndicatorValueChangedEvent event, Emitter<AlertFormState> emit) {
    state.indicatorValueController?.text = event.indicatorValue;
    emit(state.copyWith(inputVersion: state.inputVersion + 1));
  }

  @override
  Future<void> close() async {
    // Realiza dispose de los controladores de texto para evitar fugas de memoria.
    state.indicatorValueController?.dispose();
    state.conditionValueController?.dispose();
    state.conditionValue2Controller?.dispose();
    return super.close();
  }
}
