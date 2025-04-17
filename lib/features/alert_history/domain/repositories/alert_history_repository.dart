import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/alert_history/domain/models/alert_history.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

abstract class AlertHistoryRepository {
  Future<Either<Failure, List<AlertHistory>>> getAlertHistory();
  Future<Either<Failure, PageListResponseDto<AlertHistory>>>
      getAlertHistoryPaginated(PaginationQueryDto paginationQueryDto);
}
