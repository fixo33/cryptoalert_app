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

class ConditionValueChangedEvent extends AlertFormEvent {
  final String conditionValue;
  const ConditionValueChangedEvent(this.conditionValue);

  @override
  List<Object> get props => [conditionValue];
}

class ConditionValue2ChangedEvent extends AlertFormEvent {
  final String conditionvalue2;
  const ConditionValue2ChangedEvent(this.conditionvalue2);

  @override
  List<Object> get props => [conditionvalue2];
}

class IndicatorValueChangedEvent extends AlertFormEvent {
  final String indicatorValue;
  const IndicatorValueChangedEvent(this.indicatorValue);

  @override
  List<Object> get props => [indicatorValue];
}

// Evento para cambiar el intervalo seleccionado
class IntervalChangedEvent extends AlertFormEvent {
  final String interval;
  const IntervalChangedEvent(this.interval);

  @override
  List<Object> get props => [interval];
}

class NotificationsChangedEvent extends AlertFormEvent {
  final List<NotificationType> notifications;
  const NotificationsChangedEvent(this.notifications);

  @override
  List<Object> get props => [notifications];
}

// NUEVO: Agregar el evento para guardar la alerta
class SaveAlertFormEvent extends AlertFormEvent {
  const SaveAlertFormEvent();

  @override
  List<Object> get props => [];
}

class DeleteAlertEvent extends AlertFormEvent {
  const DeleteAlertEvent();

  @override
  List<Object> get props => [];
}

class UpdateAlertEvent extends AlertFormEvent {
  const UpdateAlertEvent();

  @override
  List<Object> get props => [];
}

// NUEVO: Evento para cargar datos de alerta para edición.
class LoadAlertToEditEvent extends AlertFormEvent {
  final Alert alert;
  const LoadAlertToEditEvent({required this.alert});

  @override
  List<Object> get props => [alert];
}

// NUEVO: Evento para limpiar el mensaje de error
class ClearErrorMessageEvent extends AlertFormEvent {}

// Evento para cambiar el valor de persistencia
class PersistentChangedEvent extends AlertFormEvent {
  final bool persistent;
  const PersistentChangedEvent(this.persistent);

  @override
  List<Object> get props => [persistent];
}
