import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/image_analysis/data/data_sources/abstract_chart_analysis_api.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';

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
  Future<ChartAnalysis> uploadAndAnalyze({
    required List<File> images,
    required String analysisType,
    String? title,
    String? notes,
  }) async {
    try {
      // Input validation for security
      if (images.isEmpty) {
        throw ServerException('At least one image is required', 400);
      }

      if (images.length > 5) {
        throw ServerException('Maximum 5 images allowed', 400);
      }

      _validateAnalysisType(analysisType);
      if (title != null) {
        _validateTitle(title);
      }

      // Create multipart form data
      final formData = FormData();

      // Add images
      for (int i = 0; i < images.length; i++) {
        final file = images[i];
        final fileName = file.path.split('/').last;

        // Determine content type from file extension
        String contentType = 'image/jpeg';
        if (fileName.toLowerCase().endsWith('.png')) {
          contentType = 'image/png';
        } else if (fileName.toLowerCase().endsWith('.jpg') ||
                   fileName.toLowerCase().endsWith('.jpeg')) {
          contentType = 'image/jpeg';
        }

        formData.files.add(MapEntry(
          'images',
          await MultipartFile.fromFile(
            file.path,
            filename: fileName,
            contentType: MediaType.parse(contentType),
          ),
        ));
      }

      // Add other fields
      formData.fields.add(MapEntry('analysisType', analysisType.toUpperCase()));
      if (title != null) {
        formData.fields.add(MapEntry('title', title));
      }
      if (notes != null) {
        formData.fields.add(MapEntry('notes', notes));
      }

      // Dio automatically sets the content-type to multipart/form-data when using FormData
      final response = await _dioClient.dio.post(
        '/chart-analysis/upload-and-analyze',
        data: formData,
      );

      // The backend returns a wrapper object with success, analysisId, etc.
      // We need to fetch the full analysis using the analysisId
      if (response.data['success'] == true && response.data['analysisId'] != null) {
        final analysisId = response.data['analysisId'] as String;

        // Poll for analysis completion
        return await _pollForAnalysisCompletion(analysisId);
      }

      throw ServerException('Invalid response from server', 500);
    } on DioException catch (e) {
      // Check for 401 Unauthorized
      if (e.response?.statusCode == 401) {
        throw ServerException(
          'User authentication required',
          401,
          error: 'UNAUTHORIZED',
        );
      }

      throw ServerException(
        e.response?.data['message'] ?? e.response?.data['error'] ?? 'Failed to upload and analyze images',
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

  /// Polls the backend until the analysis is completed or timeout occurs
  /// Backend status values: pending, in_progress, completed, failed
  Future<ChartAnalysis> _pollForAnalysisCompletion(String analysisId) async {
    const maxAttempts = 30; // 30 attempts * 2 seconds = 60 seconds max
    const pollInterval = Duration(seconds: 2);

    for (int attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        // Wait before polling (except first attempt)
        if (attempt > 0) {
          await Future.delayed(pollInterval);
        }

        // Fetch the analysis status
        final analysisResponse = await _dioClient.dio.get('/chart-analysis/$analysisId');

        // Extract the analysis from the success wrapper if needed
        final analysisData = analysisResponse.data['analysis'] ?? analysisResponse.data;
        final analysis = ChartAnalysis.fromJson(analysisData);

        // Check if analysis is completed with results
        if (analysis.status == AnalysisStatus.completed && analysis.analysisResult != null) {
          return analysis;
        }

        // Check if analysis failed
        if (analysis.status == AnalysisStatus.failed) {
          throw ServerException(
            'Analysis failed: ${analysis.notes ?? "Unknown error"}',
            500,
          );
        }

        // Continue polling if status is 'inProgress' or 'pending'
        // No action needed, loop continues
      } on ServerException {
        rethrow;
      } on DioException catch (e) {
        // If it's the last attempt, throw the error
        if (attempt == maxAttempts - 1) {
          throw ServerException(
            e.response?.data['message'] ?? 'Failed to fetch analysis status',
            e.response?.statusCode,
            error: e.response?.data['error'],
          );
        }
        // Otherwise, continue polling (network error, retry)
      }
    }

    // Timeout: Analysis took too long
    throw ServerException(
      'Analysis timeout: The analysis is taking longer than expected. Please check the history later.',
      408, // Request Timeout
    );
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