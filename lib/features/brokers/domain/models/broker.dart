class Broker {
  final String id;
  final String name;
  final String displayName;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Icon? icon;

  Broker({
    required this.id,
    required this.name,
    required this.displayName,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.icon,
  });

  factory Broker.fromJson(Map<String, dynamic> json) {
    return Broker(
      id: json['_id'] as String,
      name: json['name'] as String,
      displayName: json['displayName'] as String,
      isActive: json['isActive'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      icon: json['icon'] != null ? Icon.fromJson(json['icon']) : null,
    );
  }
}

class Icon {
  final String contentType;
  final String data;

  Icon({required this.contentType, required this.data});

  factory Icon.fromJson(Map<String, dynamic> json) {
    return Icon(
      contentType: json['contentType'] as String,
      data: json['data'] as String,
    );
  }
}
