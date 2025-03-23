class PricingOption {
  final String id;
  // final int duration;
  final double monthly;
  final double annually;
  // final String type;
  // final DateTime createdAt;
  // final DateTime updatedAt;

  PricingOption({
    required this.id,
    // required this.duration,
    required this.monthly,
    required this.annually,
    // required this.type,
    // required this.createdAt,
    // required this.updatedAt,
  });

  factory PricingOption.fromJson(Map<String, dynamic> json) {
    return PricingOption(
      id: json['_id'] as String,
      // // duration: json['duration'] as int,
      monthly: (json['monthly'] is int)
          ? (json['monthly'] as int).toDouble()
          : json['monthly'] as double,
      annually: (json['annually'] is int)
          ? (json['annually'] as int).toDouble()
          : json['annually'] as double,
      // type: json['type'] as String,
      // // createdAt: DateTime.parse(json['createdAt'] as String),
      // updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'monthly': monthly,
      'annually': annually,
    };
  }
}
