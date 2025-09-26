import 'package:equatable/equatable.dart';

enum SmartMoneyFlowType {
  accumulation,
  distribution,
}

extension SmartMoneyFlowTypeExtension on SmartMoneyFlowType {
  String get value {
    switch (this) {
      case SmartMoneyFlowType.accumulation:
        return 'ACCUMULATION';
      case SmartMoneyFlowType.distribution:
        return 'DISTRIBUTION';
    }
  }

  static SmartMoneyFlowType fromString(String type) {
    switch (type.toUpperCase()) {
      case 'ACCUMULATION':
        return SmartMoneyFlowType.accumulation;
      case 'DISTRIBUTION':
        return SmartMoneyFlowType.distribution;
      default:
        return SmartMoneyFlowType.accumulation;
    }
  }
}

class SmartMoneyFlow extends Equatable {
  final SmartMoneyFlowType type;
  final List<double> liquidityZones;
  final double strength;
  final String description;

  const SmartMoneyFlow({
    required this.type,
    required this.liquidityZones,
    required this.strength,
    required this.description,
  });

  @override
  List<Object> get props => [type, liquidityZones, strength, description];

  factory SmartMoneyFlow.fromJson(Map<String, dynamic> json) {
    return SmartMoneyFlow(
      type: SmartMoneyFlowTypeExtension.fromString(json['type'] as String),
      liquidityZones: (json['liquidityZones'] as List).map((e) => (e as num).toDouble()).toList(),
      strength: (json['strength'] as num).toDouble(),
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.value,
      'liquidityZones': liquidityZones,
      'strength': strength,
      'description': description,
    };
  }
}