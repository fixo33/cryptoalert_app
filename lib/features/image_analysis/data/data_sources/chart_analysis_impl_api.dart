import 'package:dio/dio.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/image_analysis/data/data_sources/abstract_chart_analysis_api.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';

class ChartAnalysisImplApi extends AbstractChartAnalysisApi {
  final DioClient _dioClient;

  ChartAnalysisImplApi(this._dioClient);

  @override
  Future<ChartAnalysis> createChartAnalysis({
    required String title,
    required List<String> imageUrls,
    required String analysisType,
    String? notes,
  }) async {
    try {
      // Input validation for security
      _validateImageUrls(imageUrls);
      _validateTitle(title);
      _validateAnalysisType(analysisType);
      final response = await _dioClient.dio.post(
        '/chart-analysis',
        data: {
          'title': title,
          'imageUrls': imageUrls,
          'analysisType': analysisType,
          'notes': notes,
        },
      );
      return ChartAnalysis.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data['message'] ?? 'Failed to create chart analysis',
        e.response?.statusCode,
        error: e.response?.data['error'],
      );
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), 0);
    }
  }

  @override
  Future<List<ChartAnalysis>> getAnalysisHistory({
    int page = 1,
    int limit = 20,
    String? title,
    String? dateFrom,
    String? dateTo,
    String? type,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (title != null) 'title': title,
        if (dateFrom != null) 'dateFrom': dateFrom,
        if (dateTo != null) 'dateTo': dateTo,
        if (type != null) 'type': type,
        if (status != null) 'status': status,
      };

      final response = await _dioClient.dio.get(
        '/analysis-history',
        queryParameters: queryParams,
      );

      final List<dynamic> analysisData = response.data['data'] ?? response.data;
      return analysisData
          .map((json) => ChartAnalysis.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data['message'] ?? 'Failed to fetch analysis history',
        e.response?.statusCode,
        error: e.response?.data['error'],
      );
    } catch (e) {
      throw ServerException(e.toString(), 0);
    }
  }

  @override
  Future<ChartAnalysis> getAnalysisById(String id) async {
    try {
      final response = await _dioClient.dio.get('/analysis-history/$id');
      return ChartAnalysis.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data['message'] ?? 'Failed to fetch analysis',
        e.response?.statusCode,
        error: e.response?.data['error'],
      );
    } catch (e) {
      throw ServerException(e.toString(), 0);
    }
  }

  @override
  Future<void> deleteAnalysis(String id) async {
    try {
      await _dioClient.dio.delete('/analysis-history/$id');
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data['message'] ?? 'Failed to delete analysis',
        e.response?.statusCode,
        error: e.response?.data['error'],
      );
    } catch (e) {
      throw ServerException(e.toString(), 0);
    }
  }

  @override
  Future<AnalysisQuota> getAnalysisQuota() async {
    try {
      final response = await _dioClient.dio.get('/chart-analysis/quota');
      return AnalysisQuota.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data['message'] ?? 'Failed to fetch analysis quota',
        e.response?.statusCode,
        error: e.response?.data['error'],
      );
    } catch (e) {
      throw ServerException(e.toString(), 0);
    }
  }

  void _validateImageUrls(List<String> imageUrls) {
    if (imageUrls.isEmpty) {
      throw ServerException('At least one image URL is required', 400);
    }

    if (imageUrls.length > 10) {
      throw ServerException('Maximum 10 images allowed', 400);
    }

    for (final url in imageUrls) {
      if (url.trim().isEmpty) {
        throw ServerException('Image URL cannot be empty', 400);
      }

      // Basic URL format validation
      final urlPattern = RegExp(
        r'^https?:\/\/[^\s/$.?#].[^\s]*$',
        caseSensitive: false,
      );

      if (!urlPattern.hasMatch(url)) {
        throw ServerException('Invalid image URL format: $url', 400);
      }

      // Security: Only allow specific domains or patterns if needed
      // This can be extended based on security requirements
      final uri = Uri.tryParse(url);
      if (uri == null) {
        throw ServerException('Malformed image URL: $url', 400);
      }

      // Check URL length to prevent extremely long URLs
      if (url.length > 2048) {
        throw ServerException('Image URL too long (max 2048 characters)', 400);
      }

      // Basic security checks - prevent suspicious URLs
      final lowercaseUrl = url.toLowerCase();
      final suspiciousPatterns = [
        'javascript:',
        'data:',
        'file://',
        'ftp://',
        'localhost',
        '127.0.0.1',
        '0.0.0.0',
      ];

      for (final pattern in suspiciousPatterns) {
        if (lowercaseUrl.contains(pattern)) {
          throw ServerException('Suspicious URL pattern detected: $pattern', 400);
        }
      }
    }
  }

  void _validateTitle(String title) {
    if (title.trim().isEmpty) {
      throw ServerException('Analysis title cannot be empty', 400);
    }

    if (title.length > 200) {
      throw ServerException('Analysis title too long (max 200 characters)', 400);
    }

    // Basic XSS prevention
    if (title.contains('<') || title.contains('>') || title.contains('script')) {
      throw ServerException('Invalid characters in title', 400);
    }
  }

  void _validateAnalysisType(String analysisType) {
    final validTypes = ['TECHNICAL', 'WYCKOFF', 'SMART_MONEY', 'COMPREHENSIVE'];

    if (!validTypes.contains(analysisType.toUpperCase())) {
      throw ServerException('Invalid analysis type: $analysisType', 400);
    }
  }
}