class BrokerResponseDto {
  final String id;
  final String name;
  final String displayName;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  BrokerResponseDto({
    required this.id,
    required this.name,
    required this.displayName,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory BrokerResponseDto.fromJson(Map<String, dynamic> json) {
    return BrokerResponseDto(
      id: json['_id'] as String,
      name: json['name'] as String,
      displayName: json['displayName'] as String,
      isActive: json['isActive'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

class BrokerSelectOptionDto {
  final String value;
  final String label;

  BrokerSelectOptionDto({
    required this.value,
    required this.label,
  });

  factory BrokerSelectOptionDto.fromJson(Map<String, dynamic> json) {
    return BrokerSelectOptionDto(
      value: json['value'] as String,
      label: json['label'] as String,
    );
  }
}
