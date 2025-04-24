import 'package:dio/dio.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/alert_history/data/dtos/alert_history_dto.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

abstract class AlertHistoryApi {
  Future<List<AlertHistoryDTO>> fetchAlertHistory();
  Future<PageListResponseDto<AlertHistoryDTO>> fetchAlertHistoryPaginated(
      PaginationQueryDto paginationQueryDto);
}

class AlertHistoryApiImpl implements AlertHistoryApi {
  final DioClient dio;

  AlertHistoryApiImpl(this.dio);

  @override
  Future<List<AlertHistoryDTO>> fetchAlertHistory() async {
    try {
      final response = await dio.dio.get('/alert-history');
      return (response.data['data'] as List)
          .map((json) => AlertHistoryDTO.fromJson(json))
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
  Future<PageListResponseDto<AlertHistoryDTO>> fetchAlertHistoryPaginated(
      PaginationQueryDto paginationQueryDto) async {
    try {
      final response = await dio.dio.get(
        '/alert-history',
        queryParameters: {
          'page': paginationQueryDto.page,
          'limit': paginationQueryDto.limit,
          'sortBy': paginationQueryDto.sortBy,
          'direction': paginationQueryDto.direction,
        },
      );
      final data = (response.data['data'] as List)
          .map((item) => AlertHistoryDTO.fromJson(item))
          .toList();
      return PageListResponseDto<AlertHistoryDTO>(
        data: data,
        total: response.data['total'],
        page: response.data['page'],
        limit: response.data['limit'],
        totalPages: response.data['totalPages'],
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
}
