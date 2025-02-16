part of 'alert_form_bloc.dart';

class AlertFormState extends Equatable {
  final String errorMessage;
  final bool isSubmitting;
  final bool isSuccess;
  final bool isFailure;

  final String selectedBroker;
  final String selectedSymbol;
  final AlertType? selectedType;
  final String? selectedInterval;
  final TextEditingController? indicatorValueController;
  final String? selectedVolume;
  final AlertConditionType? selectedCondition;
  final TextEditingController? conditionValueController;
  final TextEditingController? conditionValue2Controller;
  final String? selectedActivation;
  final List<NotificationType> selectedNotifications;

  const AlertFormState({
    this.isSubmitting = false,
    this.isSuccess = false,
    this.isFailure = false,
    this.errorMessage = '',
    this.selectedBroker = 'Binance',
    this.selectedSymbol = 'BTCUSDT',
    this.selectedType = AlertType.PRICE,
    this.indicatorValueController,
    this.selectedVolume = '5x',
    this.selectedCondition,
    this.conditionValueController,
    this.conditionValue2Controller,
    this.selectedActivation = 'Once',
    this.selectedNotifications = const [],
    this.selectedInterval = '1h',
  });

  @override
  List<Object?> get props => [
        isSubmitting,
        isSuccess,
        isFailure,
        errorMessage,
        selectedBroker,
        selectedSymbol,
        selectedType,
        indicatorValueController,
        selectedVolume,
        selectedCondition,
        conditionValueController,
        conditionValue2Controller,
        selectedActivation,
        selectedNotifications,
        selectedInterval,
      ];

  AlertFormState copyWith({
    String? errorMessage,
    bool? isSubmitting,
    bool? isSuccess,
    bool? isFailure,
    String? selectedBroker,
    String? selectedSymbol,
    AlertType? selectedType,
    TextEditingController? indicatorValueController,
    //TextEditingController( text: selectedType == AlertType.RSI ? '14' : '20')
    String? selectedVolume,
    AlertConditionType? selectedCondition,
    TextEditingController? conditionValueController,
    TextEditingController? conditionValue2Controller,
    String? selectedActivation,
    List<NotificationType>? selectedNotifications,
    String? selectedInterval,
  }) {
    return AlertFormState(
      errorMessage: errorMessage ?? this.errorMessage,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isSuccess: isSuccess ?? this.isSuccess,
      isFailure: isFailure ?? this.isFailure,
      selectedBroker: selectedBroker ?? this.selectedBroker,
      selectedSymbol: selectedSymbol ?? this.selectedSymbol,
      selectedType: selectedType ?? this.selectedType,
      indicatorValueController:
          indicatorValueController ?? this.indicatorValueController,
      selectedVolume: selectedVolume ?? this.selectedVolume,
      selectedCondition: selectedCondition ?? this.selectedCondition,
      conditionValueController:
          conditionValueController ?? this.conditionValueController,
      conditionValue2Controller:
          conditionValue2Controller ?? this.conditionValue2Controller,
      selectedActivation: selectedActivation ?? this.selectedActivation,
      selectedNotifications:
          selectedNotifications ?? this.selectedNotifications,
      selectedInterval: selectedInterval ?? this.selectedInterval,
    );
  }
}

class AlertFormInitial extends AlertFormState {}
