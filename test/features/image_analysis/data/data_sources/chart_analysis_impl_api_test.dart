import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/features/image_analysis/data/data_sources/chart_analysis_impl_api.dart';

class MockDioClient extends Mock implements DioClient {}

void main() {
  late ChartAnalysisImplApi api;
  late MockDioClient mockDioClient;

  setUp(() {
    mockDioClient = MockDioClient();
    api = ChartAnalysisImplApi(mockDioClient);
  });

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
            (e) => e.firstMessage,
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
            (e) => e.firstMessage,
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
            (e) => e.firstMessage,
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
            (e) => e.firstMessage,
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
            (e) => e.firstMessage,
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
            (e) => e.firstMessage,
            'message',
            'Image URL too long (max 2048 characters)',
          )),
        );
      });

      test('should throw error for suspicious URL patterns', () async {
        // URLs that pass regex but get caught by suspicious pattern check
        final suspiciousUrls = [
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
              (e) => e.firstMessage,
              'message',
              contains('Suspicious URL pattern detected'),
            )),
            reason: 'Should reject suspicious URL: $url',
          );
        }
      });

      test('should throw error for URLs with invalid schemes', () async {
        // URLs that get caught by regex validation
        final invalidSchemeUrls = [
          'javascript:alert("test")',
          'data:text/html,<script>alert("test")</script>',
          'file:///etc/passwd',
          'ftp://example.com/file',
        ];

        for (final url in invalidSchemeUrls) {
          expect(
            () => api.createChartAnalysis(
              title: 'Test Analysis',
              imageUrls: [url],
              analysisType: 'TECHNICAL',
            ),
            throwsA(isA<ServerException>().having(
              (e) => e.firstMessage,
              'message',
              contains('Invalid image URL format'),
            )),
            reason: 'Should reject invalid scheme URL: $url',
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
            (e) => e.firstMessage,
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
            (e) => e.firstMessage,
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
              (e) => e.firstMessage,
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
            (e) => e.firstMessage,
            'message',
            'Invalid analysis type: INVALID_TYPE',
          )),
        );
      });
    });
  });
}