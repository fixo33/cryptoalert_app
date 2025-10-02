import 'package:equatable/equatable.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_result.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_metadata.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';

class ChartAnalysis extends Equatable {
  final String? id;
  final String userId;
  final String title;
  final List<String> imageUrls;
  final AnalysisResult? analysisResult;
  final ChartAnalysisType analysisType;
  final AnalysisStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? notes;
  final bool isFavorite;
  final AnalysisMetadata? metadata;

  const ChartAnalysis({
    this.id,
    required this.userId,
    required this.title,
    required this.imageUrls,
    this.analysisResult,
    required this.analysisType,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    required this.isFavorite,
    this.metadata,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        imageUrls,
        analysisResult,
        analysisType,
        status,
        createdAt,
        updatedAt,
        notes,
        isFavorite,
        metadata,
      ];

  factory ChartAnalysis.fromJson(Map<String, dynamic> json) {
    return ChartAnalysis(
      id: json['_id'] as String?,
      userId: json['userId'] as String,
      title: json['title'] as String,
      imageUrls: List<String>.from(json['imageUrls'] as List),
      analysisResult: json['analysisResult'] != null
          ? AnalysisResult.fromJson(
              json['analysisResult'] as Map<String, dynamic>)
          : null,
      analysisType:
          ChartAnalysisTypeExtension.fromString(json['analysisType'] as String),
      status: AnalysisStatusExtension.fromString(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      notes: json['notes'] as String?,
      isFavorite: json['isFavorite'] as bool? ?? false,
      metadata: json['metadata'] != null
          ? AnalysisMetadata.fromJson(json['metadata'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'imageUrls': imageUrls,
      'analysisResult': analysisResult?.toJson(),
      'analysisType': analysisType.value,
      'status': status.value,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'notes': notes,
      'isFavorite': isFavorite,
      'metadata': metadata?.toJson(),
    };
  }

  ChartAnalysis copyWith({
    String? id,
    String? userId,
    String? title,
    List<String>? imageUrls,
    AnalysisResult? analysisResult,
    ChartAnalysisType? analysisType,
    AnalysisStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    bool? isFavorite,
    AnalysisMetadata? metadata,
  }) {
    return ChartAnalysis(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      imageUrls: imageUrls ?? this.imageUrls,
      analysisResult: analysisResult ?? this.analysisResult,
      analysisType: analysisType ?? this.analysisType,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
      metadata: metadata ?? this.metadata,
    );
  }
}
