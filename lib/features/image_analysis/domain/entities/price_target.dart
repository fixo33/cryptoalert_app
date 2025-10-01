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
        probability: (json['probability'] as num?)?.toDouble() ?? 0.0,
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

  Map<String, dynamic> toJson() {
    return {
      'type': type.value,
      'price': price,
      'probability': probability,
      'timeframe': timeframe,
      'description': description,
    };
  }
}