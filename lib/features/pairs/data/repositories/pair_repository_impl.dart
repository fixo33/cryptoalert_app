import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/pairs/domain/models/pair.dart';
import 'package:tradevigil/features/pairs/data/data_sources/abstract_pair_api.dart';
import 'package:tradevigil/features/pairs/domain/repositories/abstract_pair_repository.dart';
import 'package:dartz/dartz.dart';

class PairRepositoryImpl implements AbstractPairRepository {
  final AbstractPairApi _pairApi;

  PairRepositoryImpl(this._pairApi);

  @override
  Future<Either<Failure, List<Pair>>> findAllPairs() async {
    try {
      final result = await _pairApi.findAllPairs();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, Pair>> findPairById(String id) async {
    try {
      final result = await _pairApi.findPairById(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, Pair>> findPairByPair(String pairValue) async {
    try {
      final result = await _pairApi.findPairByPair(pairValue);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, String>> getAssetImageByName(String name) async {
    try {
      final result = _pairApi.getAssetImageByName(name);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, String>> getBaseImageByPair(String pair) async {
    try {
      final result = await _pairApi.getBaseImageByPair(pair);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, String>> getQuoteImageByPair(String pair) async {
    try {
      final result = await _pairApi.getQuoteImageByPair(pair);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, List<Pair>>> findByBrokerAndMarket(
      String value) async {
    try {
      final result = await _pairApi.findByBrokerAndMarket(value);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }
}
