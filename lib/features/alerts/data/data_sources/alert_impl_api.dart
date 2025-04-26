import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:tradevigil/features/alerts/data/data_sources/abstract_alert_api.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';
import 'package:dio/dio.dart';

class AlertImplApi implements AbstractAlertApi {
  final DioClient _dioClient;

  AlertImplApi(this._dioClient);

  @override
  Future<void> createAlert(Alert alert) async {
    try {
      await _dioClient.dio.post(
        '/alerts',
        data: alert.toJson(),
      );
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
  Future<List<Alert>> getAllAlerts() async {
    try {
      final response = await _dioClient.dio.get('/alerts');
      return (response.data as List)
          .map((alert) => Alert.fromJson(alert))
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
  Future<Alert> getAlertById(String id) async {
    try {
      final response = await _dioClient.dio.get('/alerts/$id');
      return Alert.fromJson(response.data);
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
  Future<void> updateAlert(String id, Alert alert) async {
    try {
      await _dioClient.dio.patch(
        '/alerts/$id',
        data: alert.toJson(),
      );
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
  Future<void> deleteAlert(String id) async {
    try {
      await _dioClient.dio.delete('/alerts/$id');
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
  Future<PageListResponseDto<Alert>> getUserActiveAlertsPaginated(
      PaginationQueryDto paginationQueryDto) async {
    try {
      final response = await _dioClient.dio.get(
        '/alerts/active',
        queryParameters: {
          'page': paginationQueryDto.page,
          'limit': paginationQueryDto.limit,
          'sortBy': paginationQueryDto.sortBy,
          'direction': paginationQueryDto.direction,
        },
      );
      final alerts = (response.data['data'] as List)
          .map((alert) => Alert.fromJson(alert))
          .toList();
      return PageListResponseDto<Alert>(
        data: alerts,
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
  Future<PageListResponseDto<Alert>> getUserHistoryAlertsPaginated(
      PaginationQueryDto paginationQueryDto) async {
    try {
      final response = await _dioClient.dio.get(
        '/alerts/history',
        queryParameters: {
          // 'userId': paginationQueryDto.userId,
          'page': paginationQueryDto.page,
          'limit': paginationQueryDto.limit,
          'sortBy': paginationQueryDto.sortBy,
          'direction': paginationQueryDto.direction,
        },
      );
      final alerts = (response.data['data'] as List)
          .map((alert) => Alert.fromJson(alert))
          .toList();
      return PageListResponseDto<Alert>(
        data: alerts,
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
  Future<Alert> changeAlertActiveStatus(String id, bool active) async {
    try {
      final response = await _dioClient.dio.post(
        '/alerts/$id/active',
        data: {'active': active},
      );
      return Alert.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
