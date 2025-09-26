import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';

class GetAnalysisHistoryUseCase extends UseCase<List<ChartAnalysis>, GetHistoryParams> {
  final AbstractChartAnalysisRepository repository;

  GetAnalysisHistoryUseCase(this.repository);

  @override
  Future<Either<Failure, List<ChartAnalysis>>> call(GetHistoryParams params) async {
    return await repository.getAnalysisHistory(
      page: params.page,
      limit: params.limit,
      title: params.title,
      dateFrom: params.dateFrom,
      dateTo: params.dateTo,
      type: params.type,
      status: params.status,
    );
  }
}

class GetHistoryParams {
  final int page;
  final int limit;
  final String? title;
  final String? dateFrom;
  final String? dateTo;
  final String? type;
  final String? status;

  GetHistoryParams({
    this.page = 1,
    this.limit = 20,
    this.title,
    this.dateFrom,
    this.dateTo,
    this.type,
    this.status,
  });
}