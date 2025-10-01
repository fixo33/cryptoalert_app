import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/image_analysis/data/data_sources/abstract_chart_analysis_api.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';

class ChartAnalysisRepositoryImpl implements AbstractChartAnalysisRepository {
  final AbstractChartAnalysisApi _api;

  ChartAnalysisRepositoryImpl(this._api);

  @override
  Future<Either<Failure, ChartAnalysis>> createChartAnalysis({
    required String title,
    required List<String> imageUrls,
    required String analysisType,
    String? notes,
  }) async {
    try {
      final result = await _api.createChartAnalysis(
        title: title,
        imageUrls: imageUrls,
        analysisType: analysisType,
        notes: notes,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }

  @override
  Future<Either<Failure, ChartAnalysis>> uploadAndAnalyze({
    required List<File> images,
    required String analysisType,
    String? title,
    String? notes,
  }) async {
    try {
      final result = await _api.uploadAndAnalyze(
        images: images,
        analysisType: analysisType,
        title: title,
        notes: notes,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }

  @override
  Future<Either<Failure, List<ChartAnalysis>>> getAnalysisHistory({
    int page = 1,
    int limit = 20,
    String? title,
    String? dateFrom,
    String? dateTo,
    String? type,
    String? status,
  }) async {
    try {
      final result = await _api.getAnalysisHistory(
        page: page,
        limit: limit,
        title: title,
        dateFrom: dateFrom,
        dateTo: dateTo,
        type: type,
        status: status,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }

  @override
  Future<Either<Failure, ChartAnalysis>> getAnalysisById(String id) async {
    try {
      final result = await _api.getAnalysisById(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAnalysis(String id) async {
    try {
      await _api.deleteAnalysis(id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }

  @override
  Future<Either<Failure, AnalysisQuota>> getAnalysisQuota() async {
    try {
      final result = await _api.getAnalysisQuota();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }
}