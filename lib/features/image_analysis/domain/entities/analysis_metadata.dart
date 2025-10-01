import 'package:equatable/equatable.dart';

class AnalysisMetadata extends Equatable {
  final int processingTimeMs;
  final int quotaConsumed;
  final int imageCount;
  final String? modelVersion;
  final String? errorMessage;
  final String? errorType;
  final Map<String, dynamic>? additionalData;

  const AnalysisMetadata({
    required this.processingTimeMs,
    required this.quotaConsumed,
    required this.imageCount,
    this.modelVersion,
    this.errorMessage,
    this.errorType,
    this.additionalData,
  });

  @override
  List<Object?> get props => [
        processingTimeMs,
        quotaConsumed,
        imageCount,
        modelVersion,
        errorMessage,
        errorType,
        additionalData,
      ];

  factory AnalysisMetadata.fromJson(Map<String, dynamic> json) {
    return AnalysisMetadata(
      processingTimeMs:
          (json['processingTimeMs'] ?? json['processingTime'] ?? 0) as int,
      quotaConsumed: (json['quotaConsumed'] ?? 0) as int,
      imageCount: (json['imageCount'] ?? 0) as int,
      modelVersion: json['modelVersion'] as String?,
      errorMessage: json['errorMessage'] as String?,
      errorType: json['errorType'] as String?,
      additionalData: json['additionalData'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'processingTimeMs': processingTimeMs,
      'quotaConsumed': quotaConsumed,
      'imageCount': imageCount,
      if (modelVersion != null) 'modelVersion': modelVersion,
      if (errorMessage != null) 'errorMessage': errorMessage,
      if (errorType != null) 'errorType': errorType,
      if (additionalData != null) 'additionalData': additionalData,
    };
  }
}
