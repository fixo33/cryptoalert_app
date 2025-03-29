import 'package:crypto_alert/data/models/user.dart';
import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/auth_bloc.dart';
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
    final validationError = _validateForm(currentState);
    if (validationError != null) {
      emit(state.copyWith(errorMessage: validationError));
      return;
    }

    // Obtener el authResponse mediante el AuthBloc
    final authState = sl<AuthBloc>().state;
    User currentUser = User(); // Inicializar userId
    if (authState is Authenticated) {
      // Asume que authResponse tiene un campo 'userId'
      currentUser = authState.authResponse.user;
    }

    // ...existing código para crear y enviar Alert...
    var alert = Alert(
      id: currentState.editingAlertId,
      userId: currentUser.id!,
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
      userCreated:
          currentState.editingAlertId == null ? currentUser.email : null,
      userUpdated:
          currentState.editingAlertId != null ? currentUser.email : null,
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
      AlertType.EMA,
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

  @override
  Future<void> close() async {
    // Limpiar contenido para dejarlo como al inicio
    return super.close();
  }
}
