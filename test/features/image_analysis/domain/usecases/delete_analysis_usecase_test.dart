import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/delete_analysis_usecase.dart';

import 'delete_analysis_usecase_test.mocks.dart';

@GenerateMocks([AbstractChartAnalysisRepository])
void main() {
  late DeleteAnalysisUseCase useCase;
  late MockAbstractChartAnalysisRepository mockRepository;

  setUp(() {
    mockRepository = MockAbstractChartAnalysisRepository();
    useCase = DeleteAnalysisUseCase(mockRepository);
  });

  group('DeleteAnalysisUseCase', () {
    test('should return success when repository call is successful', () async {
      // arrange
      const analysisId = 'analysis-123';
      final params = DeleteAnalysisParams(id: analysisId);

      when(mockRepository.deleteAnalysis(any))
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Right(null));
      verify(mockRepository.deleteAnalysis(analysisId));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ServerFailure when repository throws ServerException', () async {
      // arrange
      const analysisId = 'analysis-123';
      final params = DeleteAnalysisParams(id: analysisId);

      when(mockRepository.deleteAnalysis(any))
          .thenAnswer((_) async => const Left(ServerFailure('Server error', 500)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('Server error', 500)));
      verify(mockRepository.deleteAnalysis(analysisId));
      verifyNoMoreInteractions(mockRepository);
    });

    test('should handle different analysis IDs correctly', () async {
      // arrange
      const analysisId = 'different-analysis-456';
      final params = DeleteAnalysisParams(id: analysisId);

      when(mockRepository.deleteAnalysis(analysisId))
          .thenAnswer((_) async => const Right(null));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Right(null));
      verify(mockRepository.deleteAnalysis(analysisId));
    });

    test('should handle not found error', () async {
      // arrange
      const analysisId = 'non-existent-analysis';
      final params = DeleteAnalysisParams(id: analysisId);

      when(mockRepository.deleteAnalysis(any))
          .thenAnswer((_) async => const Left(ServerFailure('Analysis not found', 404)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('Analysis not found', 404)));
    });

    test('should handle unauthorized error', () async {
      // arrange
      const analysisId = 'unauthorized-analysis';
      final params = DeleteAnalysisParams(id: analysisId);

      when(mockRepository.deleteAnalysis(any))
          .thenAnswer((_) async => const Left(ServerFailure('Unauthorized', 401)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('Unauthorized', 401)));
    });

    test('should handle forbidden error when user does not own analysis', () async {
      // arrange
      const analysisId = 'other-user-analysis';
      final params = DeleteAnalysisParams(id: analysisId);

      when(mockRepository.deleteAnalysis(any))
          .thenAnswer((_) async => const Left(ServerFailure('Forbidden', 403)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('Forbidden', 403)));
    });

    test('should handle network error', () async {
      // arrange
      const analysisId = 'analysis-network-error';
      final params = DeleteAnalysisParams(id: analysisId);

      when(mockRepository.deleteAnalysis(any))
          .thenAnswer((_) async => const Left(ServerFailure('Network error', null)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('Network error', null)));
    });

    test('should handle empty string ID', () async {
      // arrange
      const analysisId = '';
      final params = DeleteAnalysisParams(id: analysisId);

      when(mockRepository.deleteAnalysis(any))
          .thenAnswer((_) async => const Left(ServerFailure('Invalid ID', 400)));

      // act
      final result = await useCase(params);

      // assert
      expect(result, const Left(ServerFailure('Invalid ID', 400)));
      verify(mockRepository.deleteAnalysis(analysisId));
    });
  });
}