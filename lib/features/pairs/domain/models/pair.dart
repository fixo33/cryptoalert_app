import 'package:crypto_alert/features/pairs/domain/models/asset.dart';

class Pair {
  final String? id;
  final Asset baseAsset; // Cambio a referencia de Asset
  final Asset quoteAsset; // Cambio a referencia de Asset
  final String pair;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Pair({
    this.id,
    required this.baseAsset,
    required this.quoteAsset,
    required this.pair,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory Pair.fromJson(Map<String, dynamic> json) {
    return Pair(
      id: json['_id'] as String?,
      baseAsset: Asset.fromJson(json['baseAsset']),
      quoteAsset: Asset.fromJson(json['quoteAsset']),
      pair: json['pair'] as String,
      isActive: json['isActive'] as bool,
      createdAt:
          json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'baseAsset': baseAsset.toJson(),
      'quoteAsset': quoteAsset.toJson(),
      'pair': pair,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }
}
