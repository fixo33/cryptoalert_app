enum AlertType {
  PRICE,
  PERCENTAGE,
  VOLUME,
  RSI,
  EMA,
}

enum AlertConditionType {
  CROSS_UP,
  CROSS_DOWN,
  GREATER_THAN,
  LESS_THAN,
  ENTERING_CHANNEL,
  EXITING_CHANNEL,
  UPWARD_MOVEMENT,
  DOWNWARD_MOVEMENT,
  UPWARD_PERCENTAGE_MOVEMENT,
  PERCENTAGE_MOVEMENT,
  PERCENTAGE_CHANGE,
  PERCENTAGE_GOES_UP,
  PERCENTAGE_GOES_DOWN,
}

enum NotificationType {
  PUSH,
  EMAIL,
  SMS,
  WEBHOOK,
  TELEGRAM,
  SLACK,
}

class Alert {
  final String id;
  final double? price;
  final String userId;
  final AlertType alertType;
  final List<NotificationType> notifications;
  final String brokerName;
  final String symbol;
  final AlertConditionType alertCondition;
  final double? indicatorValue;
  final double? conditionValue;
  final double? conditionValue2;
  final String? interval;
  final String? volumeMultiplier;
  final String? cooldown;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? userCreated;
  final String? userUpdated;

  Alert({
    required this.id,
    this.price,
    required this.userId,
    required this.alertType,
    required this.notifications,
    required this.brokerName,
    required this.symbol,
    required this.alertCondition,
    this.indicatorValue,
    this.conditionValue,
    this.conditionValue2,
    this.interval,
    this.volumeMultiplier,
    this.cooldown,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.userCreated,
    this.userUpdated,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['_id'] as String,
      price: json['price'] as double?,
      userId: json['userId'] as String,
      alertType: AlertType.values.firstWhere((e) => e.toString() == 'AlertType.${json['alertType']}'),
      notifications: (json['notifications'] as List)
          .map((e) => NotificationType.values.firstWhere((nt) => nt.toString() == 'NotificationType.$e'))
          .toList(),
      brokerName: json['brokerName'] as String,
      symbol: json['symbol'] as String,
      alertCondition: AlertConditionType.values.firstWhere((e) => e.toString() == 'AlertConditionType.${json['alertCondition']}'),
      indicatorValue: json['indicatorValue'] as double?,
      conditionValue: json['conditionValue'] as double?,
      conditionValue2: json['conditionValue2'] as double?,
      interval: json['interval'] as String?,
      volumeMultiplier: json['volumeMultiplier'] as String?,
      cooldown: json['cooldown'] as String?,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      userCreated: json['userCreated'] as String?,
      userUpdated: json['userUpdated'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'price': price,
      'userId': userId,
      'alertType': alertType.toString().split('.').last,
      'notifications': notifications.map((e) => e.toString().split('.').last).toList(),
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
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'userCreated': userCreated,
      'userUpdated': userUpdated,
    };
  }
}
