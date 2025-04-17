import 'package:tradevigil/features/alert_history/domain/models/alert_history_with_images_dto.dart';
import 'package:equatable/equatable.dart';

abstract class AlertHistoryState extends Equatable {
  const AlertHistoryState();
  @override
  List<Object> get props => [];
}

class AlertHistoryInitial extends AlertHistoryState {}

class AlertHistoryLoading extends AlertHistoryState {}

class AlertHistoryLoaded extends AlertHistoryState {
  final List<AlertHistoryWithImagesDto> alerts;
  final int currentPage;
  final bool hasReachedMax;

  const AlertHistoryLoaded({
    required this.alerts,
    required this.currentPage,
    required this.hasReachedMax,
  });

  AlertHistoryLoaded copyWith({
    List<AlertHistoryWithImagesDto>? alerts,
    int? currentPage,
    bool? hasReachedMax,
  }) {
    return AlertHistoryLoaded(
      alerts: alerts ?? this.alerts,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object> get props => [alerts, currentPage, hasReachedMax];
}

class AlertHistoryError extends AlertHistoryState {
  final String message;
  const AlertHistoryError(this.message);
  @override
  List<Object> get props => [message];
}
