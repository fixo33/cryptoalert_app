import 'package:crypto_alert/data/models/pricing_option.dart';

class Plan {
  final String? id;
  final String name;
  final int alertLimit;
  final int notificationLimit;
  final List<PricingOption>
      pricingOptions; // se cambió de PricingOption a List<PricingOption>
  final bool isPublic;
  final List<String> features;
  final DateTime createdAt;

  Plan({
    this.id,
    required this.name,
    required this.alertLimit,
    required this.notificationLimit,
    required this.pricingOptions,
    required this.isPublic,
    required this.features,
    required this.createdAt,
  });

  factory Plan.fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['_id'] as String?,
      name: json['name'] as String,
      alertLimit: json['alertLimit'] as int,
      notificationLimit: json['notificationLimit'] as int,
      pricingOptions: (json['pricingOptions'] as List)
          .map((e) => PricingOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      isPublic: json['public'] as bool,
      features: List<String>.from(json['features'] as List),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
      'name': name,
      'alertLimit': alertLimit,
      'notificationLimit': notificationLimit,
      'pricingOptions': pricingOptions.map((e) => e.toJson()).toList(),
      'public': isPublic,
      'features': features,
      'createdAt': createdAt.toIso8601String(),
    };
    if (id != null) {
      data['_id'] = id!;
    }
    return data;
  }
}
