import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';

abstract class AbstractChartAnalysisRepository {
  Future<Either<Failure, ChartAnalysis>> createChartAnalysis({
    required String title,
    required List<String> imageUrls,
    required String analysisType,
    String? notes,
  });

  Future<Either<Failure, ChartAnalysis>> uploadAndAnalyze({
    required List<File> images,
    required String analysisType,
    String? title,
    String? notes,
  });

  Future<Either<Failure, List<ChartAnalysis>>> getAnalysisHistory({
    int page = 1,
    int limit = 20,
    String? title,
    String? dateFrom,
    String? dateTo,
    String? type,
    String? status,
  });

  Future<Either<Failure, ChartAnalysis>> getAnalysisById(String id);

  Future<Either<Failure, void>> deleteAnalysis(String id);

  Future<Either<Failure, AnalysisQuota>> getAnalysisQuota();
}