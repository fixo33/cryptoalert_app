import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';

class UploadAndAnalyzeUseCase extends UseCase<ChartAnalysis, UploadAndAnalyzeParams> {
  final AbstractChartAnalysisRepository repository;

  UploadAndAnalyzeUseCase(this.repository);

  @override
  Future<Either<Failure, ChartAnalysis>> call(UploadAndAnalyzeParams params) async {
    return await repository.uploadAndAnalyze(
      images: params.images,
      analysisType: params.analysisType,
      title: params.title,
      notes: params.notes,
    );
  }
}

class UploadAndAnalyzeParams {
  final List<File> images;
  final String analysisType;
  final String? title;
  final String? notes;

  UploadAndAnalyzeParams({
    required this.images,
    required this.analysisType,
    this.title,
    this.notes,
  });
}
