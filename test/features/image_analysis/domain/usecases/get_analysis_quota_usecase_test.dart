import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/repositories/abstract_chart_analysis_repository.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';

import 'get_analysis_quota_usecase_test.mocks.dart';

@GenerateMocks([AbstractChartAnalysisRepository])
void main() {
  late GetAnalysisQuotaUseCase useCase;
  late MockAbstractChartAnalysisRepository mockRepository;

  setUp(() {
    mockRepository = MockAbstractChartAnalysisRepository();
    useCase = GetAnalysisQuotaUseCase(mockRepository);
  });

  final testQuota = AnalysisQuota(
    totalQuota: 100,
    usedQuota: 10,
    remainingQuota: 90,
    resetDate: DateTime.parse('2023-02-01T00:00:00.000Z'),
    planType: 'Premium',
    isUnlimited: false,
  );

  final unlimitedQuota = AnalysisQuota(
    totalQuota: -1,
    usedQuota: 50,
    remainingQuota: -1,
    resetDate: DateTime.parse('2023-02-01T00:00:00.000Z'),
    planType: 'Enterprise',
    isUnlimited: true,
  );

  final exceededQuota = AnalysisQuota(
    totalQuota: 10,
    usedQuota: 10,
    remainingQuota: 0,
    resetDate: DateTime.parse('2023-02-01T00:00:00.000Z'),
    planType: 'Basic',
    isUnlimited: false,
  );

  group('GetAnalysisQuotaUseCase', () {
    test('should return AnalysisQuota when repository call is successful', () async {
      // arrange
      when(mockRepository.getAnalysisQuota())
          .thenAnswer((_) async => Right(testQuota));

      // act
      final result = await useCase(NoParams());

      // assert
      expect(result, Right(testQuota));
      verify(mockRepository.getAnalysisQuota());
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return ServerFailure when repository throws ServerException', () async {
      // arrange
      when(mockRepository.getAnalysisQuota())
          .thenAnswer((_) async => const Left(ServerFailure('Server error', 500)));

      // act
      final result = await useCase(NoParams());

      // assert
      expect(result, const Left(ServerFailure('Server error', 500)));
      verify(mockRepository.getAnalysisQuota());
      verifyNoMoreInteractions(mockRepository);
    });

    test('should return unlimited quota for enterprise users', () async {
      // arrange
      when(mockRepository.getAnalysisQuota())
          .thenAnswer((_) async => Right(unlimitedQuota));

      // act
      final result = await useCase(NoParams());

      // assert
      expect(result, Right(unlimitedQuota));
      expect(result.fold((l) => false, (quota) => quota.isUnlimited), true);
      expect(result.fold((l) => false, (quota) => quota.hasQuotaRemaining), true);
    });

    test('should return exceeded quota when user has no remaining quota', () async {
      // arrange
      when(mockRepository.getAnalysisQuota())
          .thenAnswer((_) async => Right(exceededQuota));

      // act
      final result = await useCase(NoParams());

      // assert
      expect(result, Right(exceededQuota));
      expect(result.fold((l) => true, (quota) => quota.hasQuotaRemaining), false);
    });

    test('should handle unauthorized error', () async {
      // arrange
      when(mockRepository.getAnalysisQuota())
          .thenAnswer((_) async => const Left(ServerFailure('Unauthorized', 401)));

      // act
      final result = await useCase(NoParams());

      // assert
      expect(result, const Left(ServerFailure('Unauthorized', 401)));
    });

    test('should handle network error', () async {
      // arrange
      when(mockRepository.getAnalysisQuota())
          .thenAnswer((_) async => const Left(ServerFailure('Network error', null)));

      // act
      final result = await useCase(NoParams());

      // assert
      expect(result, const Left(ServerFailure('Network error', null)));
    });

    test('should validate quota calculations', () async {
      // arrange
      final customQuota = AnalysisQuota(
        totalQuota: 50,
        usedQuota: 30,
        remainingQuota: 20,
        resetDate: DateTime.parse('2023-02-01T00:00:00.000Z'),
        planType: 'Pro',
        isUnlimited: false,
      );

      when(mockRepository.getAnalysisQuota())
          .thenAnswer((_) async => Right(customQuota));

      // act
      final result = await useCase(NoParams());

      // assert
      expect(result, Right(customQuota));
      result.fold(
        (failure) => fail('Should not fail'),
        (quota) {
          expect(quota.totalQuota, 50);
          expect(quota.usedQuota, 30);
          expect(quota.remainingQuota, 20);
          expect(quota.hasQuotaRemaining, true);
          expect(quota.planType, 'Pro');
        },
      );
    });
  });
}