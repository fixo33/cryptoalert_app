part of 'alert_form_bloc.dart';

abstract class AlertFormEvent extends Equatable {
  const AlertFormEvent();

  @override
  List<Object> get props => [];
}

class AlertInitialEvent extends AlertFormEvent {}

// Evento para cambiar el broker seleccionado
class BrokerChangedEvent extends AlertFormEvent {
  final String broker;
  const BrokerChangedEvent(this.broker);

  @override
  List<Object> get props => [broker];
}

// Evento para cambiar el símbolo seleccionado
class SymbolChangedEvent extends AlertFormEvent {
  final String symbol;
  const SymbolChangedEvent(this.symbol);

  @override
  List<Object> get props => [symbol];
}

// Evento para cambiar el tipo de alerta
class AlertTypeChangedEvent extends AlertFormEvent {
  final AlertType alertType;
  const AlertTypeChangedEvent(this.alertType);

  @override
  List<Object> get props => [alertType];
}

// Evento para cambiar el volumen seleccionado
class VolumeChangedEvent extends AlertFormEvent {
  final String volume;
  const VolumeChangedEvent(this.volume);

  @override
  List<Object> get props => [volume];
}

// Evento para cambiar la condición seleccionada
class ConditionChangedEvent extends AlertFormEvent {
  final AlertConditionType condition;
  const ConditionChangedEvent(this.condition);

  @override
  List<Object> get props => [condition];
}

// Evento para cambiar la activación seleccionada
class ActivationChangedEvent extends AlertFormEvent {
  final String activation;
  const ActivationChangedEvent(this.activation);

  @override
  List<Object> get props => [activation];
}

// Evento para cambiar el intervalo seleccionado
class IntervalChangedEvent extends AlertFormEvent {
  final String interval;
  const IntervalChangedEvent(this.interval);

  @override
  List<Object> get props => [interval];
}
