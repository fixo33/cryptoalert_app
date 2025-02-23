import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/core/network/error/exceptions.dart';
import 'package:crypto_alert/features/brokers/domain/dto/broker_dto.dart';
import 'package:crypto_alert/features/brokers/domain/models/broker.dart';
import 'package:crypto_alert/features/brokers/data/data_sources/abstract_broker_api.dart';
import 'package:dio/dio.dart';

class BrokerImplApi implements AbstractBrokerApi {
  final DioClient _dioClient;

  BrokerImplApi(this._dioClient);

  @override
  Future<List<BrokerResponseDto>> getAllBrokers() async {
    try {
      final response = await _dioClient.dio.get('/brokers');
      return (response.data as List)
          .map((broker) => BrokerResponseDto.fromJson(broker))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<Broker> getBrokerById(String id) async {
    try {
      final response = await _dioClient.dio.get('/brokers/$id');
      return Broker.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<Broker> getBrokerByName(String name) async {
    try {
      final response = await _dioClient.dio.get('/brokers/name/$name');
      return Broker.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<List<BrokerSelectOptionDto>> getBrokerSelectOptions() async {
    try {
      final response = await _dioClient.dio.get('/brokers/select-options');
      return (response.data as List)
          .map((broker) => BrokerSelectOptionDto.fromJson(broker))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<String> getBrokerImageById(String id) async {
    try {
      final baseUrl = _dioClient.dio.options.baseUrl;
      return '$baseUrl/brokers/$id/image';
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<String> getBrokerImageByName(String name) async {
    try {
      final baseUrl = _dioClient.dio.options.baseUrl;
      return '$baseUrl/brokers/name/$name/image';
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
