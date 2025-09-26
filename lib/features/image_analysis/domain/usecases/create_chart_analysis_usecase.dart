import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';

class CreateChartAnalysisUseCase extends UseCase<ChartAnalysis, CreateAnalysisParams> {
  final AbstractChartAnalysisRepository repository;

  CreateChartAnalysisUseCase(this.repository);

  @override
  Future<Either<Failure, ChartAnalysis>> call(CreateAnalysisParams params) async {
    return await repository.createChartAnalysis(
      title: params.title,
      imageUrls: params.imageUrls,
      analysisType: params.analysisType,
      notes: params.notes,
    );
  }
}

class CreateAnalysisParams {
  final String title;
  final List<String> imageUrls;
  final String analysisType;
  final String? notes;

  CreateAnalysisParams({
    required this.title,
    required this.imageUrls,
    required this.analysisType,
    this.notes,
  });
}