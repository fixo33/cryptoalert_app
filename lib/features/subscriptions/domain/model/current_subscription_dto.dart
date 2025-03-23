import 'package:crypto_alert/features/plans/domain/model/plan.dart';

class PopulatedSubscription {
  final String id;
  final String userId;
  final Plan plan; // se cambió de dynamic a Plan
  final String currentMonth;
  final int alertLimit;
  final int notificationLimit;
  final int alertsUsed;
  final int alertsUnlocked;
  final int adsWatched;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime expiresAt;

  PopulatedSubscription({
    required this.id,
    required this.userId,
    required this.plan, // ahora de tipo Plan
    required this.currentMonth,
    required this.alertLimit,
    required this.notificationLimit,
    required this.alertsUsed,
    required this.alertsUnlocked,
    required this.adsWatched,
    required this.createdAt,
    required this.updatedAt,
    required this.expiresAt,
  });

  factory PopulatedSubscription.fromJson(Map<String, dynamic> json) {
    return PopulatedSubscription(
      id: json['_id'] as String,
      userId: json['userId'] as String,
      plan: Plan.fromJson(
          json['planId'] as Map<String, dynamic>), // se utiliza Plan.fromJson
      currentMonth: json['currentMonth'] as String,
      alertLimit: json['alertLimit'] as int,
      notificationLimit: json['notificationLimit'] as int,
      alertsUsed: json['alertsUsed'] as int,
      alertsUnlocked: json['alertsUnlocked'] as int,
      adsWatched: json['adsWatched'] as int,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      expiresAt: DateTime.parse(json['expiresAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'planId': plan.toJson(), // serialización de Plan
      'currentMonth': currentMonth,
      'alertLimit': alertLimit,
      'notificationLimit': notificationLimit,
      'alertsUsed': alertsUsed,
      'alertsUnlocked': alertsUnlocked,
      'adsWatched': adsWatched,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'expiresAt': expiresAt.toIso8601String(),
    };
  }
}

class CurrentSubscriptionDto {
  final PopulatedSubscription subscription;
  final bool isActive;

  CurrentSubscriptionDto({
    required this.subscription,
    required this.isActive,
  });

  factory CurrentSubscriptionDto.fromJson(Map<String, dynamic> json) {
    return CurrentSubscriptionDto(
      subscription: PopulatedSubscription.fromJson(json['subscription']),
      isActive: json['isActive'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subscription': subscription.toJson(),
      'isActive': isActive,
    };
  }
}
