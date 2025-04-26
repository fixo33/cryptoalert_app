import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:tradevigil/features/alerts/data/data_sources/abstract_alert_api.dart';
import 'package:tradevigil/features/alerts/domain/repositories/abstract_alert_repository.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';
import 'package:dartz/dartz.dart';

class AlertRepositoryImpl implements AbstractAlertRepository {
  final AbstractAlertApi _alertApi;

  AlertRepositoryImpl(this._alertApi);

  @override
  Future<Either<Failure, void>> createAlert(Alert alert) async {
    try {
      await _alertApi.createAlert(alert);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, List<Alert>>> getAllAlerts() async {
    try {
      final result = await _alertApi.getAllAlerts();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, Alert>> getAlertById(String id) async {
    try {
      final result = await _alertApi.getAlertById(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, void>> updateAlert(String id, Alert alert) async {
    try {
      await _alertApi.updateAlert(id, alert);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAlert(String id) async {
    try {
      await _alertApi.deleteAlert(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, PageListResponseDto<Alert>>>
      getUserActiveAlertsPaginated(
          PaginationQueryDto paginationQueryDto) async {
    try {
      final response =
          await _alertApi.getUserActiveAlertsPaginated(paginationQueryDto);
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, PageListResponseDto<Alert>>>
      getUserHistoryAlertsPaginated(
          PaginationQueryDto paginationQueryDto) async {
    try {
      final response =
          await _alertApi.getUserHistoryAlertsPaginated(paginationQueryDto);
      return Right(response);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, Alert>> changeAlertActiveStatus(
      String id, bool active) async {
    try {
      final result = await _alertApi.changeAlertActiveStatus(id, active);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }
}
