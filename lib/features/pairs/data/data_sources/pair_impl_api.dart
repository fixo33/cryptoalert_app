import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/pairs/domain/models/pair.dart';
import 'package:tradevigil/features/pairs/data/data_sources/abstract_pair_api.dart';
import 'package:dio/dio.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

class PairImplApi implements AbstractPairApi {
  final DioClient _dioClient;
  final String baseUrl;

  PairImplApi(this._dioClient) : baseUrl = _dioClient.dio.options.baseUrl;

  @override
  Future<List<Pair>> findAllPairs() async {
    try {
      final response = await _dioClient.dio.get('/pairs');
      final pairs = (response.data as List)
          .map((pairJson) => Pair.fromJson(pairJson))
          .toList();
      return pairs;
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

  @override
  Future<String> getBaseImageByPair(String pair) async {
    return '$baseUrl/pairs/base-image/$pair';
  }

  @override
  Future<String> getQuoteImageByPair(String pair) async {
    return '$baseUrl/pairs/quote-image/$pair';
  }

  @override
  Future<PageListResponseDto<Pair>> findByBrokerAndMarket(
      String value, PaginationQueryDto paginationQueryDto) async {
    try {
      final response = await _dioClient.dio.get(
        '/pairs/by-broker-and-market/$value',
        queryParameters: {
          'page': paginationQueryDto.page,
          'limit': paginationQueryDto.limit,
          'sortBy': paginationQueryDto.sortBy,
          'direction': paginationQueryDto.direction,
        },
      );
      final pairs = (response.data['data'] as List)
          .map((pairJson) => Pair.fromJson(pairJson))
          .toList();
      return PageListResponseDto<Pair>(
        data: pairs,
        total: response.data['total'],
        page: response.data['page'],
        limit: response.data['limit'],
        totalPages: response.data['totalPages'],
      );
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<PageListResponseDto<Pair>> searchPairs(
      PairSearchQueryDto queryDto) async {
    try {
      final response = await _dioClient.dio.get(
        '/pairs/search',
        queryParameters: {
          'q': queryDto.q,
          'broker_marketType': queryDto.brokerMarketType,
          'page': queryDto.page,
          'limit': queryDto.limit,
          'sortBy': queryDto.sortBy,
          'direction': queryDto.direction,
        },
      );
      final pairs = (response.data['data'] as List)
          .map((pairJson) => Pair.fromJson(pairJson))
          .toList();
      return PageListResponseDto<Pair>(
        data: pairs,
        total: response.data['total'],
        page: response.data['page'],
        limit: response.data['limit'],
        totalPages: response.data['totalPages'],
      );
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
