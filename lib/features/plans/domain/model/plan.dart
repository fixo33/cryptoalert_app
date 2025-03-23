import 'package:crypto_alert/data/models/pricing_option.dart';

class Plan {
  final String name;
  final int alertLimit;
  final int notificationLimit;
  final PricingOption pricing;
  final bool isPublic;
  final List<String> features;
  final DateTime createdAt;

  Plan({
    required this.name,
    required this.alertLimit,
    required this.notificationLimit,
    required this.pricing,
    required this.isPublic,
    required this.features,
    required this.createdAt,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      name: json['name'] as String,
      alertLimit: json['alertLimit'] as int,
      notificationLimit: json['notificationLimit'] as int,
      pricing: PricingOption.fromJson(json['pricing'] as Map<String, dynamic>),
      isPublic: json['public'] as bool,
      features: List<String>.from(json['features'] as List),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'alertLimit': alertLimit,
      'notificationLimit': notificationLimit,
      'pricing': pricing.toJson(),
      'public': isPublic,
      'features': features,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
