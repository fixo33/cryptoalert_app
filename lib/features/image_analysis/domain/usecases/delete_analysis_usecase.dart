import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';

class DeleteAnalysisUseCase extends UseCase<void, DeleteAnalysisParams> {
  final AbstractChartAnalysisRepository repository;

  DeleteAnalysisUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(DeleteAnalysisParams params) async {
    return await repository.deleteAnalysis(params.id);
  }
}

class DeleteAnalysisParams {
  final String id;

  DeleteAnalysisParams({required this.id});
}