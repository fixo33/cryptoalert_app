import 'package:tradevigil/features/alert_history/data/dtos/alert_snapshot_dto.dart';
import 'package:tradevigil/features/alerts/domain/models/alert.dart';

class AlertHistoryDTO {
  final Alert alert;
  final String userId;
  final DateTime executedAt;
  final num? evaluatedValue;
  final String status;
  final List<String> notifiedChannels;
  final Map<String, dynamic>? metadata;
  final AlertSnapshotDTO? alertSnapshot;

  AlertHistoryDTO({
    required this.alert,
    required this.userId,
    required this.executedAt,
    this.evaluatedValue,
    required this.status,
    required this.notifiedChannels,
    this.metadata,
    this.alertSnapshot,
  });

  factory AlertHistoryDTO.fromJson(Map<String, dynamic> json) {
    return AlertHistoryDTO(
      alert: Alert.fromJson(json['alertId']),
      userId: json['userId'],
      executedAt: DateTime.parse(json['executedAt']),
      evaluatedValue: json['evaluatedValue'],
      status: json['status'],
      notifiedChannels: List<String>.from(json['notifiedChannels'] ?? []),
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
      alertSnapshot: json['alertSnapshot'] != null
          ? AlertSnapshotDTO.fromJson(json['alertSnapshot'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'alertId': alert.toJson(),
      'userId': userId,
      'executedAt': executedAt.toIso8601String(),
      'evaluatedValue': evaluatedValue,
      'status': status,
      'notifiedChannels': notifiedChannels,
      'metadata': metadata,
      'alertSnapshot': alertSnapshot?.toJson(),
    };
  }
}
