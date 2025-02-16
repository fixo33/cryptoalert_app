import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
  }

  void _onInitialize(AlertInitialEvent event, Emitter<AlertFormState> emit) {
    emit(state.copyWith(
      selectedBroker: 'Binance',
      selectedSymbol: 'BTCUSDT',
      selectedType: AlertType.PRICE,
      selectedVolume: '5x',
      selectedActivation: 'Once',
      selectedNotifications: [],
      conditionValueController: TextEditingController(),
      conditionValue2Controller: TextEditingController(),
      indicatorValueController: TextEditingController(),
      selectedCondition: null,
    ));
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
}
