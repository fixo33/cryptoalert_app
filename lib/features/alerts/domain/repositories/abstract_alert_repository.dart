import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/shared/domain/models/data_request_params.dart';
import 'package:dartz/dartz.dart';

abstract class AbstractAlertRepository {
  Future<Either<Failure, void>> createAlert(Alert alert);
  Future<Either<Failure, List<Alert>>> getAllAlerts();
  Future<Either<Failure, Alert>> getAlertById(String id);
  Future<Either<Failure, void>> updateAlert(String id, Alert alert);
  Future<Either<Failure, void>> deleteAlert(String id);

  // Nuevos métodos, ahora usando PaginationQueryDto
  Future<Either<Failure, PageListResponseDto<Alert>>>
      getUserActiveAlertsPaginated(PaginationQueryDto paginationQueryDto);
  Future<Either<Failure, PageListResponseDto<Alert>>>
      getUserHistoryAlertsPaginated(PaginationQueryDto paginationQueryDto);
}
