import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';

class AlertWithImagesDto extends Alert {
  final String baseImageUrl;
  final String quoteImageUrl;

  AlertWithImagesDto({
    String? id,
    required String userId,
    required AlertType alertType,
    required List<NotificationType> notifications,
    String? brokerName,
    required String symbol,
    AlertConditionType? alertCondition,
    double? indicatorValue,
    double? conditionValue,
    double? conditionValue2,
    String? interval,
    String? volumeMultiplier,
    String? cooldown,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userCreated,
    String? userUpdated,
    bool active = false,
    bool persistent = false,
    bool notified = false,
    DateTime? lastNotifiedAt,
    required this.baseImageUrl,
    required this.quoteImageUrl,
  }) : super(
          id: id,
          userId: userId,
          alertType: alertType,
          notifications: notifications,
          brokerName: brokerName,
          symbol: symbol,
          alertCondition: alertCondition,
          indicatorValue: indicatorValue,
          conditionValue: conditionValue,
          conditionValue2: conditionValue2,
          interval: interval,
          volumeMultiplier: volumeMultiplier,
          cooldown: cooldown,
          note: note,
          createdAt: createdAt,
          updatedAt: updatedAt,
          userCreated: userCreated,
          userUpdated: userUpdated,
          active: active,
          persistent: persistent,
          notified: notified,
          lastNotifiedAt: lastNotifiedAt,
        );

  factory AlertWithImagesDto.fromAlert(
    Alert alert,
    String baseImageUrl,
    String quoteImageUrl,
  ) {
    return AlertWithImagesDto(
      id: alert.id,
      userId: alert.userId,
      alertType: alert.alertType,
      notifications: alert.notifications,
      brokerName: alert.brokerName,
      symbol: alert.symbol,
      alertCondition: alert.alertCondition,
      indicatorValue: alert.indicatorValue,
      conditionValue: alert.conditionValue,
      conditionValue2: alert.conditionValue2,
      interval: alert.interval,
      volumeMultiplier: alert.volumeMultiplier,
      cooldown: alert.cooldown,
      note: alert.note,
      createdAt: alert.createdAt,
      updatedAt: alert.updatedAt,
      userCreated: alert.userCreated,
      userUpdated: alert.userUpdated,
      baseImageUrl: baseImageUrl,
      quoteImageUrl: quoteImageUrl,
      active: alert.active,
      persistent: alert.persistent,
      notified: alert.notified,
      lastNotifiedAt: alert.lastNotifiedAt,
    );
  }

  // ...existing code (como toJson)...
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json.addAll({
      'baseImageUrl': baseImageUrl,
      'quoteImageUrl': quoteImageUrl,
    });
    return json;
  }
}
