import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/alert_history/data/datasources/alert_history_api.dart';
import 'package:tradevigil/features/alert_history/data/dtos/alert_history_dto.dart';
import 'package:tradevigil/features/alert_history/domain/models/alert_history.dart';
import 'package:tradevigil/features/alert_history/domain/repositories/alert_history_repository.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';
import 'package:dartz/dartz.dart';

class AlertHistoryRepositoryImpl implements AlertHistoryRepository {
  final AlertHistoryApi api;

  AlertHistoryRepositoryImpl({
    required this.api,
  });

  @override
  Future<Either<Failure, List<AlertHistory>>> getAlertHistory() async {
    try {
      final List<AlertHistoryDTO> dtos = await api.fetchAlertHistory();
      return Right(dtos.map((dto) => AlertHistory.fromDto(dto)).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, PageListResponseDto<AlertHistory>>>
      getAlertHistoryPaginated(PaginationQueryDto paginationQueryDto) async {
    try {
      final dtoPage = await api.fetchAlertHistoryPaginated(paginationQueryDto);
      return Right(PageListResponseDto<AlertHistory>(
        data: dtoPage.data.map((dto) => AlertHistory.fromDto(dto)).toList(),
        total: dtoPage.total,
        page: dtoPage.page,
        limit: dtoPage.limit,
        totalPages: dtoPage.totalPages,
      ));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }
}
