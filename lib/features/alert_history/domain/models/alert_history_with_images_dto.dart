import 'package:tradevigil/features/alert_history/data/dtos/alert_snapshot_dto.dart';
import 'package:tradevigil/features/alert_history/domain/models/alert_history.dart';
import 'package:tradevigil/features/alerts/domain/models/alert_with_images_dto.dart';

class AlertHistoryWithImagesDto {
  final AlertWithImagesDto alert;
  final String userId;
  final DateTime executedAt;
  final num? evaluatedValue;
  final String status;
  final List<String> notifiedChannels;
  final Map<String, dynamic>? metadata;
  final AlertSnapshotDTO? alertSnapshot;

  AlertHistoryWithImagesDto({
    required this.alert,
    required this.userId,
    required this.executedAt,
    this.evaluatedValue,
    required this.status,
    required this.notifiedChannels,
    this.metadata,
    this.alertSnapshot,
  });

  factory AlertHistoryWithImagesDto.fromAlertHistory(
    AlertHistory alertHistory,
    AlertWithImagesDto alertWithImages,
  ) {
    return AlertHistoryWithImagesDto(
      alert: alertWithImages,
      userId: alertHistory.userId,
      executedAt: alertHistory.executedAt,
      evaluatedValue: alertHistory.evaluatedValue,
      status: alertHistory.status,
      notifiedChannels: alertHistory.notifiedChannels,
      metadata: alertHistory.metadata,
      alertSnapshot: alertHistory.alertSnapshot,
    );
  }
}
