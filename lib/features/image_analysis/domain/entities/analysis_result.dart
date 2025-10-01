import 'package:equatable/equatable.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/technical_pattern.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/price_target.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/risk_assessment.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/order_block.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/smart_money_flow.dart';

class AnalysisResult extends Equatable {
  final String summary;
  final List<TechnicalPattern> technicalPatterns;
  final List<PriceTarget> priceTargets;
  final RiskAssessment riskAssessment;
  final String? wyckoffPhase;
  final List<OrderBlock>? orderBlocks;
  final SmartMoneyFlow? smartMoneyFlow;
  final double confidence;
  final DateTime timestamp;

  const AnalysisResult({
    required this.summary,
    required this.technicalPatterns,
    required this.priceTargets,
    required this.riskAssessment,
    this.wyckoffPhase,
    this.orderBlocks,
    this.smartMoneyFlow,
    required this.confidence,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
        summary,
        technicalPatterns,
        priceTargets,
        riskAssessment,
        wyckoffPhase,
        orderBlocks,
        smartMoneyFlow,
        confidence,
        timestamp,
      ];

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    try {
      return AnalysisResult(
        summary: json['summary'] as String? ?? '',
        technicalPatterns: json['technicalPatterns'] != null
            ? (json['technicalPatterns'] as List)
                .map((e) => TechnicalPattern.fromJson(e as Map<String, dynamic>))
                .toList()
            : [],
        priceTargets: json['priceTargets'] != null
            ? (json['priceTargets'] as List)
                .map((e) => PriceTarget.fromJson(e as Map<String, dynamic>))
                .toList()
            : [],
        riskAssessment: json['riskAssessment'] != null
            ? RiskAssessment.fromJson(json['riskAssessment'] as Map<String, dynamic>)
            : RiskAssessment.empty(),
        wyckoffPhase: json['wyckoffPhase'] as String?,
        orderBlocks: json['orderBlocks'] != null
            ? (json['orderBlocks'] as List)
                .map((e) => OrderBlock.fromJson(e as Map<String, dynamic>))
                .toList()
            : null,
        smartMoneyFlow: json['smartMoneyFlow'] != null
            ? SmartMoneyFlow.fromJson(json['smartMoneyFlow'] as Map<String, dynamic>)
            : null,
        confidence: _normalizeConfidence(json['confidence']),
        timestamp: json['timestamp'] != null
            ? DateTime.parse(json['timestamp'] as String)
            : DateTime.now(),
      );
    } catch (e) {
      // If parsing fails, return a minimal valid result
      return AnalysisResult(
        summary: json['summary'] as String? ?? 'Analysis incomplete',
        technicalPatterns: [],
        priceTargets: [],
        riskAssessment: RiskAssessment.empty(),
        confidence: 0.0,
        timestamp: DateTime.now(),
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
      'summary': summary,
      'technicalPatterns': technicalPatterns.map((e) => e.toJson()).toList(),
      'priceTargets': priceTargets.map((e) => e.toJson()).toList(),
      'riskAssessment': riskAssessment.toJson(),
      'wyckoffPhase': wyckoffPhase,
      'orderBlocks': orderBlocks?.map((e) => e.toJson()).toList(),
      'smartMoneyFlow': smartMoneyFlow?.toJson(),
      'confidence': confidence * 100, // Convert back to 0-100 for backend
      'timestamp': timestamp.toIso8601String(),
    };
  }
}