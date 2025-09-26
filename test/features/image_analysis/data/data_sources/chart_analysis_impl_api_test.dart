import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dio/dio.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/image_analysis/data/data_sources/chart_analysis_impl_api.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';

class MockDioClient extends Mock implements DioClient {}
class MockDio extends Mock implements Dio {}

void main() {
  late ChartAnalysisImplApi api;
  late MockDioClient mockDioClient;
  late MockDio mockDio;

  setUp(() {
    mockDioClient = MockDioClient();
    mockDio = MockDio();
    when(mockDioClient.dio).thenReturn(mockDio);
    api = ChartAnalysisImplApi(mockDioClient);
  });

  final testAnalysis = ChartAnalysis(
    id: '1',
    userId: 'user123',
    title: 'Test Analysis',
    imageUrls: const ['https://example.com/image1.jpg'],
    analysisType: ChartAnalysisType.technical,
    status: AnalysisStatus.completed,
    createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
    updatedAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
    isFavorite: false,
  );

  group('ChartAnalysisImplApi - Input Validation', () {
    group('Image URL Validation', () {
      test('should throw error when image URLs list is empty', () async {
        // arrange, act & assert
        expect(
          () => api.createChartAnalysis(
            title: 'Test Analysis',
            imageUrls: [],
            analysisType: 'TECHNICAL',
          ),
          throwsA(isA<ServerException>().having(
            (e) => e.message,
            'message',
            'At least one image URL is required',
          )),
        );
      });

      test('should throw error when more than 10 images provided', () async {
        // arrange
        final tooManyUrls = List.generate(11, (i) => 'https://example.com/image$i.jpg');

        // act & assert
        expect(
          () => api.createChartAnalysis(
            title: 'Test Analysis',
            imageUrls: tooManyUrls,
            analysisType: 'TECHNICAL',
          ),
          throwsA(isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Maximum 10 images allowed',
          )),
        );
      });

      test('should throw error for empty image URL', () async {
        // arrange, act & assert
        expect(
          () => api.createChartAnalysis(
            title: 'Test Analysis',
            imageUrls: ['https://example.com/valid.jpg', ''],
            analysisType: 'TECHNICAL',
          ),
          throwsA(isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Image URL cannot be empty',
          )),
        );
      });

      test('should throw error for invalid URL format', () async {
        // arrange, act & assert
        expect(
          () => api.createChartAnalysis(
            title: 'Test Analysis',
            imageUrls: ['invalid-url'],
            analysisType: 'TECHNICAL',
          ),
          throwsA(isA<ServerException>().having(
            (e) => e.message,
            'message',
            contains('Invalid image URL format'),
          )),
        );
      });

      test('should throw error for malformed URL', () async {
        // arrange, act & assert
        expect(
          () => api.createChartAnalysis(
            title: 'Test Analysis',
            imageUrls: ['http://[invalid-url'],
            analysisType: 'TECHNICAL',
          ),
          throwsA(isA<ServerException>().having(
            (e) => e.message,
            'message',
            contains('Malformed image URL'),
          )),
        );
      });

      test('should throw error for URLs that are too long', () async {
        // arrange
        final longUrl = 'https://example.com/' + 'a' * 2050;

        // act & assert
        expect(
          () => api.createChartAnalysis(
            title: 'Test Analysis',
            imageUrls: [longUrl],
            analysisType: 'TECHNICAL',
          ),
          throwsA(isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Image URL too long (max 2048 characters)',
          )),
        );
      });

      test('should throw error for suspicious URL patterns', () async {
        final suspiciousUrls = [
          'javascript:alert("test")',
          'data:text/html,<script>alert("test")</script>',
          'file:///etc/passwd',
          'ftp://example.com/file',
          'http://localhost/image.jpg',
          'http://127.0.0.1/image.jpg',
          'http://0.0.0.0/image.jpg',
        ];

        for (final url in suspiciousUrls) {
          expect(
            () => api.createChartAnalysis(
              title: 'Test Analysis',
              imageUrls: [url],
              analysisType: 'TECHNICAL',
            ),
            throwsA(isA<ServerException>().having(
              (e) => e.message,
              'message',
              contains('Suspicious URL pattern detected'),
            )),
            reason: 'Should reject suspicious URL: $url',
          );
        }
      });

      test('should accept valid HTTPS URLs', () async {
        // arrange
        final validUrls = [
          'https://example.com/image.jpg',
          'https://cdn.example.com/images/chart1.png',
          'http://secure-site.org/data/image.jpeg',
        ];

        when(mockDio.post(any, data: anyNamed('data')))
            .thenAnswer((_) async => Response(
                  data: testAnalysis.toJson(),
                  statusCode: 200,
                  requestOptions: RequestOptions(path: '/chart-analysis'),
                ));

        // act & assert - should not throw
        for (final url in validUrls) {
          expect(
            () => api.createChartAnalysis(
              title: 'Test Analysis',
              imageUrls: [url],
              analysisType: 'TECHNICAL',
            ),
            returnsNormally,
            reason: 'Should accept valid URL: $url',
          );
        }
      });
    });

    group('Title Validation', () {
      test('should throw error for empty title', () async {
        // arrange, act & assert
        expect(
          () => api.createChartAnalysis(
            title: '',
            imageUrls: ['https://example.com/image.jpg'],
            analysisType: 'TECHNICAL',
          ),
          throwsA(isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Analysis title cannot be empty',
          )),
        );
      });

      test('should throw error for title that is too long', () async {
        // arrange
        final longTitle = 'a' * 201;

        // act & assert
        expect(
          () => api.createChartAnalysis(
            title: longTitle,
            imageUrls: ['https://example.com/image.jpg'],
            analysisType: 'TECHNICAL',
          ),
          throwsA(isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Analysis title too long (max 200 characters)',
          )),
        );
      });

      test('should throw error for title with suspicious characters', () async {
        final suspiciousTitles = [
          'Title with <script>',
          'Title with > character',
          'Title with script keyword',
        ];

        for (final title in suspiciousTitles) {
          expect(
            () => api.createChartAnalysis(
              title: title,
              imageUrls: ['https://example.com/image.jpg'],
              analysisType: 'TECHNICAL',
            ),
            throwsA(isA<ServerException>().having(
              (e) => e.message,
              'message',
              'Invalid characters in title',
            )),
            reason: 'Should reject suspicious title: $title',
          );
        }
      });
    });

    group('Analysis Type Validation', () {
      test('should throw error for invalid analysis type', () async {
        // arrange, act & assert
        expect(
          () => api.createChartAnalysis(
            title: 'Test Analysis',
            imageUrls: ['https://example.com/image.jpg'],
            analysisType: 'INVALID_TYPE',
          ),
          throwsA(isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Invalid analysis type: INVALID_TYPE',
          )),
        );
      });

      test('should accept valid analysis types', () async {
        final validTypes = ['TECHNICAL', 'WYCKOFF', 'SMART_MONEY', 'COMPREHENSIVE'];

        when(mockDio.post(any, data: anyNamed('data')))
            .thenAnswer((_) async => Response(
                  data: testAnalysis.toJson(),
                  statusCode: 200,
                  requestOptions: RequestOptions(path: '/chart-analysis'),
                ));

        for (final type in validTypes) {
          expect(
            () => api.createChartAnalysis(
              title: 'Test Analysis',
              imageUrls: ['https://example.com/image.jpg'],
              analysisType: type,
            ),
            returnsNormally,
            reason: 'Should accept valid type: $type',
          );
        }
      });
    });
  });
}