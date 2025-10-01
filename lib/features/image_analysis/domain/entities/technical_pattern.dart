import 'package:equatable/equatable.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/technical_pattern_type.dart';

class TechnicalPattern extends Equatable {
  final TechnicalPatternType type;
  final double confidence;
  final String description;
  final double? priceLevel;
  final String? timeframe;

  const TechnicalPattern({
    required this.type,
    required this.confidence,
    required this.description,
    this.priceLevel,
    this.timeframe,
  });

  @override
  List<Object?> get props => [type, confidence, description, priceLevel, timeframe];

  factory TechnicalPattern.fromJson(Map<String, dynamic> json) {
    try {
      return TechnicalPattern(
        type: TechnicalPatternTypeExtension.fromString(json['type'] as String? ?? 'SUPPORT_RESISTANCE'),
        confidence: (json['confidence'] as num?)?.toDouble() ??
                   (json['probability'] as num?)?.toDouble() ?? 0.0,
        description: json['description'] as String? ?? '',
        priceLevel: json['priceLevel'] != null ? (json['priceLevel'] as num).toDouble() : null,
        timeframe: json['timeframe'] as String?,
      );
    } catch (e) {
      return const TechnicalPattern(
        type: TechnicalPatternType.supportResistance,
        confidence: 0.0,
        description: 'Pattern parsing failed',
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.value,
      'confidence': confidence,
      'description': description,
      'priceLevel': priceLevel,
      'timeframe': timeframe,
    };
  }
}