import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/create_chart_analysis_usecase.dart';

import 'create_chart_analysis_usecase_test.mocks.dart';

@GenerateMocks([AbstractChartAnalysisRepository])
void main() {
  late CreateChartAnalysisUseCase useCase;
  late MockAbstractChartAnalysisRepository mockRepository;

  setUp(() {
    mockRepository = MockAbstractChartAnalysisRepository();
    useCase = CreateChartAnalysisUseCase(mockRepository);
  });

  final testAnalysis = ChartAnalysis(
    id: '1',
    userId: 'user123',
    title: 'Test Analysis',
    imageUrls: const ['url1', 'url2'],
    analysisType: ChartAnalysisType.technical,
    status: AnalysisStatus.completed,
    createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
    updatedAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
    isFavorite: false,
  );

  group('CreateChartAnalysisUseCase', () {
    test('should return ChartAnalysis when repository call is successful', () async {
      // arrange
      final params = CreateAnalysisParams(
        title: 'Test Analysis',
        imageUrls: ['url1', 'url2'],
        analysisType: 'TECHNICAL',
        notes: 'Test notes',
      );

      when(mockRepository.createChartAnalysis(
        title: anyNamed('title'),
        imageUrls: anyNamed('imageUrls'),
        analysisType: anyNamed('analysisType'),
        notes: anyNamed('notes'),
      )).thenAnswer((_) async => Right(testAnalysis));

      // act
      final result = await useCase(params);

      // assert
      expect(result, Right(testAnalysis));
      verify(mockRepository.createChartAnalysis(
        title: 'Test Analysis',
        imageUrls: ['url1', 'url2'],
        analysisType: 'TECHNICAL',
        notes: 'Test notes',
      ));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ServerFailure when repository throws ServerException', () async {
      // arrange
      final params = CreateAnalysisParams(
        title: 'Test Analysis',
        imageUrls: ['url1', 'url2'],
        analysisType: 'TECHNICAL',
      );

      when(mockRepository.createChartAnalysis(
        title: anyNamed('title'),
        imageUrls: anyNamed('imageUrls'),
        analysisType: anyNamed('analysisType'),
        notes: anyNamed('notes'),
      )).thenAnswer((_) async => const Left(ServerFailure('Server error', 500)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('Server error', 500)));
      verify(mockRepository.createChartAnalysis(
        title: 'Test Analysis',
        imageUrls: ['url1', 'url2'],
        analysisType: 'TECHNICAL',
        notes: null,
      ));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should handle empty image URLs list', () async {
      // arrange
      final params = CreateAnalysisParams(
        title: 'Test Analysis',
        imageUrls: [],
        analysisType: 'TECHNICAL',
      );

      when(mockRepository.createChartAnalysis(
        title: anyNamed('title'),
        imageUrls: anyNamed('imageUrls'),
        analysisType: anyNamed('analysisType'),
        notes: anyNamed('notes'),
      )).thenAnswer((_) async => const Left(ServerFailure('No images provided', 400)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('No images provided', 400)));
    });

    test('should handle different analysis types', () async {
      // arrange
      final params = CreateAnalysisParams(
        title: 'Wyckoff Analysis',
        imageUrls: ['url1'],
        analysisType: 'WYCKOFF',
      );

      final wyckoffAnalysis = testAnalysis.copyWith(
        title: 'Wyckoff Analysis',
        analysisType: ChartAnalysisType.wyckoff,
      );

      when(mockRepository.createChartAnalysis(
        title: anyNamed('title'),
        imageUrls: anyNamed('imageUrls'),
        analysisType: anyNamed('analysisType'),
        notes: anyNamed('notes'),
      )).thenAnswer((_) async => Right(wyckoffAnalysis));

      // act
      final result = await useCase(params);

      // assert
      expect(result, Right(wyckoffAnalysis));
      verify(mockRepository.createChartAnalysis(
        title: 'Wyckoff Analysis',
        imageUrls: ['url1'],
        analysisType: 'WYCKOFF',
        notes: null,
      ));
    });

    test('should handle network failure', () async {
      // arrange
      final params = CreateAnalysisParams(
        title: 'Test Analysis',
        imageUrls: ['url1'],
        analysisType: 'TECHNICAL',
      );

      when(mockRepository.createChartAnalysis(
        title: anyNamed('title'),
        imageUrls: anyNamed('imageUrls'),
        analysisType: anyNamed('analysisType'),
        notes: anyNamed('notes'),
      )).thenAnswer((_) async => const Left(ServerFailure('Network error', null)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('Network error', null)));
    });
  });
}