import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/pairs/domain/models/pair.dart';
import 'package:tradevigil/features/pairs/data/data_sources/abstract_pair_api.dart';
import 'package:dio/dio.dart';

class PairImplApi implements AbstractPairApi {
  final DioClient _dioClient;
  final String baseUrl;

  PairImplApi(this._dioClient) : baseUrl = _dioClient.dio.options.baseUrl;

  @override
  Future<List<Pair>> findAllPairs() async {
    try {
      final response = await _dioClient.dio.get('/pairs');
      return (response.data as List)
          .map((pairJson) => Pair.fromJson(pairJson))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<Pair> findPairById(String id) async {
    try {
      final response = await _dioClient.dio.get('/pairs/$id');
      return Pair.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<Pair> findPairByPair(String pairValue) async {
    try {
      final response = await _dioClient.dio.get('/pairs/pair/$pairValue');
      return Pair.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  String getAssetImageByName(String assetName) {
    try {
      return '$baseUrl/assets/bySymbol/$assetName/image';
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  // Implementación de los nuevos métodos para endpoints de imágenes
  @override
  Future<String> getBaseImageByPair(String pair) async {
    return '$baseUrl/pairs/base-image/$pair';
  }

  @override
  Future<String> getQuoteImageByPair(String pair) async {
    return '$baseUrl/pairs/quote-image/$pair';
  }

  // Implementación del nuevo método para buscar por broker y mercado
  @override
  Future<List<Pair>> findByBrokerAndMarket(String value) async {
    try {
      final response =
          await _dioClient.dio.get('/pairs/by-broker-and-market/$value');
      return (response.data as List)
          .map((pairJson) => Pair.fromJson(pairJson))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
