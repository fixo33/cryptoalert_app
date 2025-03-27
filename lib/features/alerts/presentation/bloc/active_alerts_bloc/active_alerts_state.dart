import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert_with_images_dto.dart';
import 'package:equatable/equatable.dart';

abstract class ActiveAlertsState extends Equatable {
  const ActiveAlertsState();
  @override
  List<Object> get props => [];
}

class ActiveAlertsInitial extends ActiveAlertsState {}

class ActiveAlertsLoading extends ActiveAlertsState {}

class ActiveAlertsLoaded extends ActiveAlertsState {
  final List<AlertWithImagesDto> alerts;
  final int currentPage;
  final bool hasReachedMax;

  const ActiveAlertsLoaded({
    required this.alerts,
    required this.currentPage,
    required this.hasReachedMax,
  });

  ActiveAlertsLoaded copyWith({
    List<AlertWithImagesDto>? alerts,
    int? currentPage,
    bool? hasReachedMax,
  }) {
    return ActiveAlertsLoaded(
      alerts: alerts ?? this.alerts,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object> get props => [alerts, currentPage, hasReachedMax];
}

class ActiveAlertsError extends ActiveAlertsState {
  final String message;
  const ActiveAlertsError(this.message);
  @override
  List<Object> get props => [message];
}
