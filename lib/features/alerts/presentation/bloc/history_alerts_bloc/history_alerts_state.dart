import 'package:crypto_alert/features/alerts/domain/models/alert_with_images_dto.dart';
import 'package:equatable/equatable.dart';

abstract class HistoryAlertsState extends Equatable {
  const HistoryAlertsState();
  @override
  List<Object> get props => [];
}

class HistoryAlertsInitial extends HistoryAlertsState {}

class HistoryAlertsLoading extends HistoryAlertsState {}

class HistoryAlertsLoaded extends HistoryAlertsState {
  final List<AlertWithImagesDto> alerts;
  final int currentPage;
  final bool hasReachedMax;

  const HistoryAlertsLoaded({
    required this.alerts,
    required this.currentPage,
    required this.hasReachedMax,
  });

  HistoryAlertsLoaded copyWith({
    List<AlertWithImagesDto>? alerts,
    int? currentPage,
    bool? hasReachedMax,
  }) {
    return HistoryAlertsLoaded(
      alerts: alerts ?? this.alerts,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object> get props => [alerts, currentPage, hasReachedMax];
}

class HistoryAlertsError extends HistoryAlertsState {
  final String message;
  const HistoryAlertsError(this.message);
  @override
  List<Object> get props => [message];
}
