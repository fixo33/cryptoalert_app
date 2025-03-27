import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';

class Alert {
  final String? id;
  final String userId;
  final AlertType alertType;
  final List<NotificationType> notifications;
  final String? brokerName;
  final String symbol;
  final AlertConditionType alertCondition;
  final double? indicatorValue;
  final double? conditionValue;
  final double? conditionValue2;
  final String? interval;
  final String? volumeMultiplier;
  final String? cooldown;
  final String? note;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? userCreated;
  final String? userUpdated;

  Alert({
    this.id,
    required this.userId,
    required this.alertType,
    required this.notifications,
    this.brokerName,
    required this.symbol,
    required this.alertCondition,
    this.indicatorValue,
    this.conditionValue,
    this.conditionValue2,
    this.interval,
    this.volumeMultiplier,
    this.cooldown,
    this.note,
    this.createdAt,
    this.updatedAt,
    this.userCreated,
    this.userUpdated,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['_id'] as String,
      userId: json['userId'] as String,
      alertType: AlertType.values.firstWhere((e) => e.key == json['alertType']),
      notifications: (json['notifications'] as List)
          .map((e) => NotificationType.values.firstWhere((nt) => nt.key == e))
          .toList(),
      brokerName: json['brokerName'] as String?,
      symbol: json['symbol'] as String,
      alertCondition: AlertConditionType.values
          .firstWhere((e) => e.key == json['alertCondition']),
      indicatorValue: json['indicatorValue'] != null
          ? (json['indicatorValue'] as num).toDouble()
          : null,
      conditionValue: json['conditionValue'] != null
          ? (json['conditionValue'] as num).toDouble()
          : null,
      conditionValue2: json['conditionValue2'] != null
          ? (json['conditionValue2'] as num).toDouble()
          : null,
      interval: json['interval'] as String?,
      volumeMultiplier: json['volumeMultiplier'] as String?,
      cooldown: json['cooldown'] as String?,
      note: json['note'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      userCreated: json['userCreated'] as String?,
      userUpdated: json['userUpdated'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'alertType': alertType.toString().split('.').last,
      'notifications':
          notifications.map((e) => e.toString().split('.').last).toList(),
      'brokerName': brokerName,
      'symbol': symbol,
      'alertCondition': alertCondition.toString().split('.').last,
      'indicatorValue': indicatorValue,
      'conditionValue': conditionValue,
      'conditionValue2': conditionValue2,
      'interval': interval,
      'volumeMultiplier': volumeMultiplier,
      'cooldown': cooldown,
      'note': note,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'userCreated': userCreated,
      'userUpdated': userUpdated,
    };
  }
}
