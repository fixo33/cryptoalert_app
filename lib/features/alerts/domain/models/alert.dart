import 'dart:ffi';

import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';

class Alert {
  final String? id;
  final String userId;
  final AlertType alertType;
  final List<NotificationType> notifications;
  final String? brokerName;
  final String symbol;
  final AlertConditionType? alertCondition;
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
  final bool active;
  final bool persistent;
  final bool notified;
  final DateTime? lastNotifiedAt;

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
    this.active = false,
    this.persistent = false,
    this.notified = false,
    this.lastNotifiedAt,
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
      active: json['active'] ?? false,
      persistent: json['persistent'] ?? false,
      notified: json['notified'] ?? false,
      lastNotifiedAt: json['lastNotifiedAt'] != null
          ? DateTime.parse(json['lastNotifiedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'alertType': alertType.key,
      'notifications': notifications.map((e) => e.key).toList(),
      'brokerName': brokerName,
      'symbol': symbol,
      'alertCondition': alertCondition?.key ?? AlertConditionType.DEFAULT.key,
      'indicatorValue': indicatorValue,
      'conditionValue': conditionValue,
      'conditionValue2': conditionValue2,
      'interval': interval,
      'volumeMultiplier': volumeMultiplier,
      'cooldown': cooldown,
      'note': note,
      'userCreated': userCreated,
      // 'active': active,
      // 'persistent': persistent,
      // 'notified': notified,
      // 'lastNotifiedAt': lastNotifiedAt?.toIso8601String(),
    };
  }
}
