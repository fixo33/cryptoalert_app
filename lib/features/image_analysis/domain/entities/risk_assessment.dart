import 'package:equatable/equatable.dart';

enum RiskLevel {
  low,
  medium,
  high,
  extreme,
}

extension RiskLevelExtension on RiskLevel {
  String get value {
    switch (this) {
      case RiskLevel.low:
        return 'LOW';
      case RiskLevel.medium:
        return 'MEDIUM';
      case RiskLevel.high:
        return 'HIGH';
      case RiskLevel.extreme:
        return 'EXTREME';
    }
  }

  static RiskLevel fromString(String level) {
    switch (level.toUpperCase()) {
      case 'LOW':
        return RiskLevel.low;
      case 'MEDIUM':
        return RiskLevel.medium;
      case 'HIGH':
        return RiskLevel.high;
      case 'EXTREME':
        return RiskLevel.extreme;
      default:
        return RiskLevel.medium;
    }
  }
}

class RiskAssessment extends Equatable {
  final RiskLevel riskLevel;
  final double rewardRatio;
  final double volatilityIndex;
  final String recommendation;
  final List<String> riskFactors;

  const RiskAssessment({
    required this.riskLevel,
    required this.rewardRatio,
    required this.volatilityIndex,
    required this.recommendation,
    required this.riskFactors,
  });

  @override
  List<Object> get props => [riskLevel, rewardRatio, volatilityIndex, recommendation, riskFactors];

  factory RiskAssessment.empty() {
    return const RiskAssessment(
      riskLevel: RiskLevel.medium,
      rewardRatio: 0.0,
      volatilityIndex: 0.0,
      recommendation: 'No assessment available',
      riskFactors: [],
    );
  }

  factory RiskAssessment.fromJson(Map<String, dynamic> json) {
    try {
      return RiskAssessment(
        riskLevel: json['riskLevel'] != null
            ? RiskLevelExtension.fromString(json['riskLevel'] as String)
            : RiskLevel.medium,
        rewardRatio: (json['rewardRatio'] as num?)?.toDouble() ??
                     (json['riskRewardRatio'] as num?)?.toDouble() ?? 0.0,
        volatilityIndex: (json['volatilityIndex'] as num?)?.toDouble() ?? 0.0,
        recommendation: json['recommendation'] as String? ??
                       (json['recommendations'] is List && (json['recommendations'] as List).isNotEmpty
                           ? (json['recommendations'] as List).first.toString()
                           : 'No recommendation available'),
        riskFactors: json['riskFactors'] != null
            ? List<String>.from(json['riskFactors'] as List)
            : [],
      );
    } catch (e) {
      return RiskAssessment.empty();
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'riskLevel': riskLevel.value,
      'rewardRatio': rewardRatio,
      'volatilityIndex': volatilityIndex,
      'recommendation': recommendation,
      'riskFactors': riskFactors,
    };
  }
}