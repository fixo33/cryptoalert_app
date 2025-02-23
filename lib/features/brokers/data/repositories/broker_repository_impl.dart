import 'package:crypto_alert/core/network/error/exceptions.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/brokers/domain/dto/broker_dto.dart';
import 'package:crypto_alert/features/brokers/domain/models/broker.dart';
import 'package:crypto_alert/features/brokers/data/data_sources/abstract_broker_api.dart';
import 'package:crypto_alert/features/brokers/domain/repositories/abstract_broker_repository.dart';
import 'package:dartz/dartz.dart';

class BrokerRepositoryImpl implements AbstractBrokerRepository {
  final AbstractBrokerApi _brokerApi;

  BrokerRepositoryImpl(this._brokerApi);

  @override
  Future<Either<Failure, List<BrokerResponseDto>>> getAllBrokers() async {
    try {
      final result = await _brokerApi.getAllBrokers();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, Broker>> getBrokerById(String id) async {
    try {
      final result = await _brokerApi.getBrokerById(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, Broker>> getBrokerByName(String name) async {
    try {
      final result = await _brokerApi.getBrokerByName(name);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, List<BrokerSelectOptionDto>>>
      getBrokerSelectOptions() async {
    try {
      final result = await _brokerApi.getBrokerSelectOptions();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, String>> getBrokerImageById(String id) async {
    try {
      final result = await _brokerApi.getBrokerImageById(id);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, String>> getBrokerImageByName(String name) async {
    try {
      final result = await _brokerApi.getBrokerImageByName(name);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    }
  }
}
