import 'package:tradevigil/features/alert_history/data/dtos/alert_snapshot_dto.dart';
import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:tradevigil/features/alert_history/data/dtos/alert_history_dto.dart';

class AlertHistory {
  final Alert alert;
  final String userId;
  final DateTime executedAt;
  final num? evaluatedValue;
  final String status;
  final List<String> notifiedChannels;
  final Map<String, dynamic>? metadata;
  final AlertSnapshotDTO? alertSnapshot;

  AlertHistory({
    required this.alert,
    required this.userId,
    required this.executedAt,
    this.evaluatedValue,
    required this.status,
    required this.notifiedChannels,
    this.metadata,
    this.alertSnapshot,
  });

  factory AlertHistory.fromDto(AlertHistoryDTO dto) {
    return AlertHistory(
      alert: dto.alert,
      userId: dto.userId,
      executedAt: dto.executedAt,
      evaluatedValue: dto.evaluatedValue,
      status: dto.status,
      notifiedChannels: dto.notifiedChannels,
      metadata: dto.metadata,
      alertSnapshot: dto.alertSnapshot,
    );
  }
}
