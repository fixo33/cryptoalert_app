import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/image_analysis/data/data_sources/abstract_chart_analysis_api.dart';
import 'package:tradevigil/features/image_analysis/data/repositories/chart_analysis_repository_impl.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_result.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/risk_assessment.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';

class MockAbstractChartAnalysisApi extends Mock
    implements AbstractChartAnalysisApi {}

void main() {
  late ChartAnalysisRepositoryImpl repository;
  late MockAbstractChartAnalysisApi mockApi;

  setUp(() {
    mockApi = MockAbstractChartAnalysisApi();
    repository = ChartAnalysisRepositoryImpl(mockApi);
  });

  group('ChartAnalysisRepositoryImpl', () {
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

    final testQuota = AnalysisQuota(
      totalQuota: 100,
      usedQuota: 10,
      remainingQuota: 90,
      resetDate: DateTime.parse('2023-02-01T00:00:00.000Z'),
      planType: 'Premium',
      isUnlimited: false,
    );

    group('createChartAnalysis', () {
      test('should return ChartAnalysis when API call is successful', () async {
        // arrange
        when(mockApi.createChartAnalysis(
          title: any as String,
          imageUrls: any as List<String>,
          analysisType: any as String,
          notes: any as String,
        )).thenAnswer((_) async => testAnalysis);

        // act
        final result = await repository.createChartAnalysis(
          title: 'Test Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
          notes: 'Test notes',
        );

        // assert
        expect(result, Right(testAnalysis));
        verify(mockApi.createChartAnalysis(
          title: 'Test Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
          notes: 'Test notes',
        ));
      });

      test('should return ServerFailure when API throws ServerException',
          () async {
        // arrange
        when(mockApi.createChartAnalysis(
          title: any as String,
          imageUrls: any as List<String>,
          analysisType: any as String,
          notes: any as String,
        )).thenThrow(ServerException('Server error', 500));

        // act
        final result = await repository.createChartAnalysis(
          title: 'Test Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
        );

        // assert
        expect(result, Left(ServerFailure('Server error', 500)));
      });
    });

    group('getAnalysisHistory', () {
      test('should return list of ChartAnalysis when API call is successful',
          () async {
        // arrange
        final testList = [testAnalysis];
        when(mockApi.getAnalysisHistory(
          page: any as int,
          limit: any as int,
          title: any as String,
          dateFrom: any as String,
          dateTo: any as String,
          type: any as String,
          status: any as String,
        )).thenAnswer((_) async => testList);

        // act
        final result = await repository.getAnalysisHistory(page: 1, limit: 20);

        // assert
        expect(result, Right(testList));
        verify(mockApi.getAnalysisHistory(
          page: 1,
          limit: 20,
          title: null,
          dateFrom: null,
          dateTo: null,
          type: null,
          status: null,
        ));
      });
    });

    group('getAnalysisById', () {
      test('should return ChartAnalysis when API call is successful', () async {
        // arrange
        when(mockApi.getAnalysisById(any as String))
            .thenAnswer((_) async => testAnalysis);

        // act
        final result = await repository.getAnalysisById('1');

        // assert
        expect(result, Right(testAnalysis));
        verify(mockApi.getAnalysisById('1'));
      });
    });

    group('deleteAnalysis', () {
      test('should return success when API call is successful', () async {
        // arrange
        when(mockApi.deleteAnalysis(any as String))
            .thenAnswer((_) async => Future.value());

        // act
        final result = await repository.deleteAnalysis('1');

        // assert
        expect(result, Right(null));
        verify(mockApi.deleteAnalysis('1'));
      });
    });

    group('getAnalysisQuota', () {
      test('should return AnalysisQuota when API call is successful', () async {
        // arrange
        when(mockApi.getAnalysisQuota()).thenAnswer((_) async => testQuota);

        // act
        final result = await repository.getAnalysisQuota();

        // assert
        expect(result, Right(testQuota));
        verify(mockApi.getAnalysisQuota());
      });
    });
  });
}
