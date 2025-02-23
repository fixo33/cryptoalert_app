import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/features/brokers/domain/dto/broker_dto.dart';
import 'package:crypto_alert/features/brokers/domain/models/broker.dart';
import 'package:dartz/dartz.dart';

abstract class AbstractBrokerRepository {
  Future<Either<Failure, List<BrokerResponseDto>>> getAllBrokers();
  Future<Either<Failure, Broker>> getBrokerById(String id);
  Future<Either<Failure, Broker>> getBrokerByName(String name);
  Future<Either<Failure, List<BrokerSelectOptionDto>>> getBrokerSelectOptions();
  Future<Either<Failure, String>> getBrokerImageById(String id);
  Future<Either<Failure, String>> getBrokerImageByName(String name);
}
