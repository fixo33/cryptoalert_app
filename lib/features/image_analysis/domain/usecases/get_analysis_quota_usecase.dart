import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';

class GetAnalysisQuotaUseCase extends UseCase<AnalysisQuota, NoParams> {
  final AbstractChartAnalysisRepository repository;

  GetAnalysisQuotaUseCase(this.repository);

  @override
  Future<Either<Failure, AnalysisQuota>> call(NoParams params) async {
    return await repository.getAnalysisQuota();
  }
}