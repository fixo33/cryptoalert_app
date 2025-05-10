class AssetIcon {
  final List<int> data;
  final String contentType;
  final String originalName;
  final int size;

  AssetIcon({
    required this.data,
    required this.contentType,
    required this.originalName,
    required this.size,
  });

  factory AssetIcon.fromJson(Map<String, dynamic> json) {
    return AssetIcon(
      data: List<int>.from(json['data']),
      contentType: json['contentType'],
      originalName: json['originalName'],
      size: json['size'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data,
      'contentType': contentType,
      'originalName': originalName,
      'size': size,
    };
  }
}

class Asset {
  final String symbol; // Ejemplo: BTC, ETH, USD, EUR
  final String name; // Ejemplo: Bitcoin, Ethereum, Dólar Estadounidense
  // final AssetIcon? icon;
  final bool? isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Asset({
    required this.symbol,
    required this.name,
    // this.icon,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Asset.fromJson(Map<String, dynamic> json) {
    return Asset(
      symbol: json['symbol'],
      name: json['name'],
      // icon: json['icon'] != null ? AssetIcon.fromJson(json['icon']) : null,
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      // 'icon': icon?.toJson(),
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
