class PricingOption {
  final String id;
  final int duration;
  final double price;
  final String type; // e.g., 'monthly', 'annually', 'quarterly'
  final DateTime createdAt;
  final DateTime updatedAt;

  PricingOption({
    required this.id,
    required this.duration,
    required this.price,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PricingOption.fromJson(Map<String, dynamic> json) {
    return PricingOption(
      id: json['_id'] as String,
      duration: json['duration'] as int,
      price: (json['price'] is int)
          ? (json['price'] as int).toDouble()
          : json['price'] as double,
      type: json['type'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'duration': duration,
      'price': price,
      'type': type,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
