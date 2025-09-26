import 'package:equatable/equatable.dart';

class AnalysisMetadata extends Equatable {
  final int processingTimeMs;
  final int quotaConsumed;
  final String modelVersion;
  final Map<String, dynamic>? additionalData;

  const AnalysisMetadata({
    required this.processingTimeMs,
    required this.quotaConsumed,
    required this.modelVersion,
    this.additionalData,
  });

  @override
  List<Object?> get props => [processingTimeMs, quotaConsumed, modelVersion, additionalData];

  factory AnalysisMetadata.fromJson(Map<String, dynamic> json) {
    return AnalysisMetadata(
      processingTimeMs: json['processingTimeMs'] as int,
      quotaConsumed: json['quotaConsumed'] as int,
      modelVersion: json['modelVersion'] as String,
      additionalData: json['additionalData'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'processingTimeMs': processingTimeMs,
      'quotaConsumed': quotaConsumed,
      'modelVersion': modelVersion,
      'additionalData': additionalData,
    };
  }
}