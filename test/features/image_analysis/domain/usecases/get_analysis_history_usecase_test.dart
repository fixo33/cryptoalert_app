import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_history_usecase.dart';

import 'get_analysis_history_usecase_test.mocks.dart';

@GenerateMocks([AbstractChartAnalysisRepository])
void main() {
  late GetAnalysisHistoryUseCase useCase;
  late MockAbstractChartAnalysisRepository mockRepository;

  setUp(() {
    mockRepository = MockAbstractChartAnalysisRepository();
    useCase = GetAnalysisHistoryUseCase(mockRepository);
  });

  final testAnalysis1 = ChartAnalysis(
    id: '1',
    userId: 'user123',
    title: 'Test Analysis 1',
    imageUrls: const ['url1', 'url2'],
    analysisType: ChartAnalysisType.technical,
    status: AnalysisStatus.completed,
    createdAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
    updatedAt: DateTime.parse('2023-01-01T00:00:00.000Z'),
    isFavorite: false,
  );

  final testAnalysis2 = ChartAnalysis(
    id: '2',
    userId: 'user123',
    title: 'Test Analysis 2',
    imageUrls: const ['url3', 'url4'],
    analysisType: ChartAnalysisType.wyckoff,
    status: AnalysisStatus.completed,
    createdAt: DateTime.parse('2023-01-02T00:00:00.000Z'),
    updatedAt: DateTime.parse('2023-01-02T00:00:00.000Z'),
    isFavorite: true,
  );

  final testAnalysisList = [testAnalysis1, testAnalysis2];

  group('GetAnalysisHistoryUseCase', () {
    test('should return list of ChartAnalysis when repository call is successful', () async {
      // arrange
      final params = GetHistoryParams();

      when(mockRepository.getAnalysisHistory(
        page: anyNamed('page'),
        limit: anyNamed('limit'),
        title: anyNamed('title'),
        dateFrom: anyNamed('dateFrom'),
        dateTo: anyNamed('dateTo'),
        type: anyNamed('type'),
        status: anyNamed('status'),
      )).thenAnswer((_) async => Right(testAnalysisList));

      // act
      final result = await useCase(params);

      // assert
      expect(result, Right(testAnalysisList));
      verify(mockRepository.getAnalysisHistory(
        page: 1,
        limit: 20,
        title: null,
        dateFrom: null,
        dateTo: null,
        type: null,
        status: null,
      ));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ServerFailure when repository throws ServerException', () async {
      // arrange
      final params = GetHistoryParams();

      when(mockRepository.getAnalysisHistory(
        page: anyNamed('page'),
        limit: anyNamed('limit'),
        title: anyNamed('title'),
        dateFrom: anyNamed('dateFrom'),
        dateTo: anyNamed('dateTo'),
        type: anyNamed('type'),
        status: anyNamed('status'),
      )).thenAnswer((_) async => const Left(ServerFailure('Server error', 500)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('Server error', 500)));
    });

    test('should pass correct pagination parameters', () async {
      // arrange
      final params = GetHistoryParams(page: 2, limit: 10);

      when(mockRepository.getAnalysisHistory(
        page: anyNamed('page'),
        limit: anyNamed('limit'),
        title: anyNamed('title'),
        dateFrom: anyNamed('dateFrom'),
        dateTo: anyNamed('dateTo'),
        type: anyNamed('type'),
        status: anyNamed('status'),
      )).thenAnswer((_) async => Right(testAnalysisList));

      // act
      final result = await useCase(params);

      // assert
      expect(result, Right(testAnalysisList));
      verify(mockRepository.getAnalysisHistory(
        page: 2,
        limit: 10,
        title: null,
        dateFrom: null,
        dateTo: null,
        type: null,
        status: null,
      ));
    });

    test('should pass correct filter parameters', () async {
      // arrange
      final params = GetHistoryParams(
        title: 'Bitcoin',
        dateFrom: '2023-01-01',
        dateTo: '2023-01-31',
        type: 'TECHNICAL',
        status: 'COMPLETED',
      );

      when(mockRepository.getAnalysisHistory(
        page: anyNamed('page'),
        limit: anyNamed('limit'),
        title: anyNamed('title'),
        dateFrom: anyNamed('dateFrom'),
        dateTo: anyNamed('dateTo'),
        type: anyNamed('type'),
        status: anyNamed('status'),
      )).thenAnswer((_) async => Right([testAnalysis1]));

      // act
      final result = await useCase(params);

      // assert
      expect(result, Right([testAnalysis1]));
      verify(mockRepository.getAnalysisHistory(
        page: 1,
        limit: 20,
        title: 'Bitcoin',
        dateFrom: '2023-01-01',
        dateTo: '2023-01-31',
        type: 'TECHNICAL',
        status: 'COMPLETED',
      ));
    });

    test('should return empty list when no analyses found', () async {
      // arrange
      final params = GetHistoryParams();

      when(mockRepository.getAnalysisHistory(
        page: anyNamed('page'),
        limit: anyNamed('limit'),
        title: anyNamed('title'),
        dateFrom: anyNamed('dateFrom'),
        dateTo: anyNamed('dateTo'),
        type: anyNamed('type'),
        status: anyNamed('status'),
      )).thenAnswer((_) async => const Right([]));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Right([]));
    });

    test('should handle unauthorized error', () async {
      // arrange
      final params = GetHistoryParams();

      when(mockRepository.getAnalysisHistory(
        page: anyNamed('page'),
        limit: anyNamed('limit'),
        title: anyNamed('title'),
        dateFrom: anyNamed('dateFrom'),
        dateTo: anyNamed('dateTo'),
        type: anyNamed('type'),
        status: anyNamed('status'),
      )).thenAnswer((_) async => const Left(ServerFailure('Unauthorized', 401)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('Unauthorized', 401)));
    });
  });
}