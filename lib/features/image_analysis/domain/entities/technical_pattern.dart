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
        confidence: _normalizeConfidence(json['confidence'] ?? json['probability']),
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

  // Helper to normalize confidence from backend (0-100) to app format (0-1)
  static double _normalizeConfidence(dynamic value) {
    if (value == null) return 0.0;
    final confidence = (value as num).toDouble();
    // If value is > 1, assume it's in 0-100 format and normalize to 0-1
    return confidence > 1.0 ? confidence / 100.0 : confidence;
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.value,
      'confidence': confidence * 100, // Convert back to 0-100 for backend
      'description': description,
      'priceLevel': priceLevel,
      'timeframe': timeframe,
    };
  }
}