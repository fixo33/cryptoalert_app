import 'dart:io';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';

abstract class AbstractChartAnalysisApi {
  Future<ChartAnalysis> createChartAnalysis({
    required String title,
    required List<String> imageUrls,
    required String analysisType,
    String? notes,
  });

  Future<ChartAnalysis> uploadAndAnalyze({
    required List<File> images,
    required String analysisType,
    String? title,
    String? notes,
  });

  Future<List<ChartAnalysis>> getAnalysisHistory({
    int page = 1,
    int limit = 20,
    String? title,
    String? dateFrom,
    String? dateTo,
    String? type,
    String? status,
  });

  Future<ChartAnalysis> getAnalysisById(String id);

  Future<void> deleteAnalysis(String id);

  Future<AnalysisQuota> getAnalysisQuota();
}