import 'package:equatable/equatable.dart';

enum OrderBlockType {
  bullish,
  bearish,
}

extension OrderBlockTypeExtension on OrderBlockType {
  String get value {
    switch (this) {
      case OrderBlockType.bullish:
        return 'BULLISH';
      case OrderBlockType.bearish:
        return 'BEARISH';
    }
  }

  static OrderBlockType fromString(String type) {
    switch (type.toUpperCase()) {
      case 'BULLISH':
        return OrderBlockType.bullish;
      case 'BEARISH':
        return OrderBlockType.bearish;
      default:
        return OrderBlockType.bullish;
    }
  }
}

class OrderBlock extends Equatable {
  final OrderBlockType type;
  final double priceHigh;
  final double priceLow;
  final double strength;
  final String description;

  const OrderBlock({
    required this.type,
    required this.priceHigh,
    required this.priceLow,
    required this.strength,
    required this.description,
  });

  @override
  List<Object> get props => [type, priceHigh, priceLow, strength, description];

  factory OrderBlock.fromJson(Map<String, dynamic> json) {
    return OrderBlock(
      type: OrderBlockTypeExtension.fromString(json['type'] as String),
      priceHigh: (json['priceHigh'] as num).toDouble(),
      priceLow: (json['priceLow'] as num).toDouble(),
      strength: (json['strength'] as num).toDouble(),
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.value,
      'priceHigh': priceHigh,
      'priceLow': priceLow,
      'strength': strength,
      'description': description,
    };
  }
}