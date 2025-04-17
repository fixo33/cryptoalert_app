import 'package:dio/dio.dart';
import 'package:tradevigil/features/alert_history/data/dtos/alert_history_dto.dart';
import 'package:tradevigil/shared/domain/models/data_request_params.dart';

abstract class AlertHistoryApi {
  Future<List<AlertHistoryDTO>> fetchAlertHistory();
  Future<PageListResponseDto<AlertHistoryDTO>> fetchAlertHistoryPaginated(
      PaginationQueryDto paginationQueryDto);
}

class AlertHistoryApiImpl implements AlertHistoryApi {
  final Dio dio;

  AlertHistoryApiImpl(this.dio);

  @override
  Future<List<AlertHistoryDTO>> fetchAlertHistory() async {
    final response = await dio.get('/alert-history');

    if (response.statusCode == 200) {
      final List<dynamic> jsonData = response.data['data'];
      return jsonData.map((json) => AlertHistoryDTO.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load alert history');
    }
  }

  @override
  Future<PageListResponseDto<AlertHistoryDTO>> fetchAlertHistoryPaginated(
      PaginationQueryDto paginationQueryDto) async {
    final response = await dio.get(
      '/alert-history',
      queryParameters: {
        'page': paginationQueryDto.page,
        'limit': paginationQueryDto.limit,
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
  }
}
