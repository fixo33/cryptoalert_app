import 'package:crypto_alert/features/brokers/domain/dto/broker_dto.dart';
import 'package:crypto_alert/features/brokers/domain/models/broker.dart';

abstract class AbstractBrokerApi {
  Future<List<BrokerResponseDto>> getAllBrokers();
  Future<Broker> getBrokerById(String id);
  Future<Broker> getBrokerByName(String name);
  Future<List<BrokerSelectOptionDto>> getBrokerSelectOptions();
  Future<String> getBrokerImageById(String id);
  Future<String> getBrokerImageByName(String name);
}
