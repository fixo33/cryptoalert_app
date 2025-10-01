import 'package:equatable/equatable.dart';

enum PriceTargetType {
  support,
  resistance,
  target,
  stopLoss,
}

extension PriceTargetTypeExtension on PriceTargetType {
  String get value {
    switch (this) {
      case PriceTargetType.support:
        return 'SUPPORT';
      case PriceTargetType.resistance:
        return 'RESISTANCE';
      case PriceTargetType.target:
        return 'TARGET';
      case PriceTargetType.stopLoss:
        return 'STOP_LOSS';
    }
  }

  static PriceTargetType fromString(String type) {
    switch (type.toUpperCase()) {
      case 'SUPPORT':
        return PriceTargetType.support;
      case 'RESISTANCE':
        return PriceTargetType.resistance;
      case 'TARGET':
        return PriceTargetType.target;
      case 'STOP_LOSS':
        return PriceTargetType.stopLoss;
      default:
        return PriceTargetType.target;
    }
  }
}

class PriceTarget extends Equatable {
  final PriceTargetType type;
  final double price;
  final double probability;
  final String? timeframe;
  final String description;

  const PriceTarget({
    required this.type,
    required this.price,
    required this.probability,
    this.timeframe,
    required this.description,
  });

  @override
  List<Object?> get props => [type, price, probability, timeframe, description];

  factory PriceTarget.fromJson(Map<String, dynamic> json) {
    try {
      return PriceTarget(
        type: PriceTargetTypeExtension.fromString(json['type'] as String? ?? 'TARGET'),
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        probability: _normalizeProbability(json['probability']),
        timeframe: json['timeframe'] as String?,
        description: json['description'] as String? ??
                    json['reasoning'] as String? ??
                    '',
      );
    } catch (e) {
      return const PriceTarget(
        type: PriceTargetType.target,
        price: 0.0,
        probability: 0.0,
        description: 'Target parsing failed',
      );
    }
  }

  // Helper to normalize probability from backend (0-100) to app format (0-1)
  static double _normalizeProbability(dynamic value) {
    if (value == null) return 0.0;
    final probability = (value as num).toDouble();
    // If value is > 1, assume it's in 0-100 format and normalize to 0-1
    return probability > 1.0 ? probability / 100.0 : probability;
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.value,
      'price': price,
      'probability': probability * 100, // Convert back to 0-100 for backend
      'timeframe': timeframe,
      'description': description,
    };
  }
}