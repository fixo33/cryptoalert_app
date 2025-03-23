class Subscription {
  final String userId;
  final String planId;
  final String currentMonth;
  final int alertLimit;
  final int notificationLimit;
  final int alertsUsed;
  final int notificationsUsed;
  final int alertsUnlocked;
  final int adsWatched;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime expiresAt;

  Subscription({
    required this.userId,
    required this.planId,
    required this.currentMonth,
    required this.alertLimit,
    required this.notificationLimit,
    this.alertsUsed = 0,
    this.notificationsUsed = 0,
    this.alertsUnlocked = 0,
    this.adsWatched = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
    required this.expiresAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      userId: json['userId'] as String,
      planId: json['planId'] as String,
      currentMonth: json['currentMonth'] as String,
      alertLimit: json['alertLimit'] as int,
      notificationLimit: json['notificationLimit'] as int,
      alertsUsed: json['alertsUsed'] as int? ?? 0,
      notificationsUsed: json['notificationsUsed'] as int? ?? 0,
      alertsUnlocked: json['alertsUnlocked'] as int? ?? 0,
      adsWatched: json['adsWatched'] as int? ?? 0,
      createdAt:
          DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt:
          DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'planId': planId,
      'currentMonth': currentMonth,
      'alertLimit': alertLimit,
      'notificationLimit': notificationLimit,
      'alertsUsed': alertsUsed,
      'notificationsUsed': notificationsUsed,
      'alertsUnlocked': alertsUnlocked,
      'adsWatched': adsWatched,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }
}
