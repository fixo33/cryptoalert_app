import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/quota_bloc/quota_bloc.dart';

import 'quota_bloc_test.mocks.dart';

@GenerateMocks([GetAnalysisQuotaUseCase])
void main() {
  late QuotaBloc bloc;
  late MockGetAnalysisQuotaUseCase mockGetQuotaUseCase;

  setUp(() {
    mockGetQuotaUseCase = MockGetAnalysisQuotaUseCase();

    bloc = QuotaBloc(
      getQuotaUseCase: mockGetQuotaUseCase,
    );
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

  group('QuotaBloc', () {
    test('initial state is QuotaInitial', () {
      expect(bloc.state, equals(const QuotaInitial()));
    });

    group('LoadQuotaEvent', () {
      blocTest<QuotaBloc, QuotaState>(
        'emits [QuotaLoading, QuotaLoaded] when load succeeds',
        build: () {
          when(mockGetQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadQuotaEvent()),
        expect: () => [
          const QuotaLoading(),
          QuotaLoaded(testQuota),
        ],
      );

      blocTest<QuotaBloc, QuotaState>(
        'emits [QuotaLoading, QuotaLoaded] for unlimited quota',
        build: () {
          when(mockGetQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(unlimitedQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadQuotaEvent()),
        expect: () => [
          const QuotaLoading(),
          QuotaLoaded(unlimitedQuota),
        ],
      );

      blocTest<QuotaBloc, QuotaState>(
        'emits [QuotaLoading, QuotaError] when load fails',
        build: () {
          when(mockGetQuotaUseCase(NoParams()))
              .thenAnswer((_) async => const Left(ServerFailure('Network error', 500)));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadQuotaEvent()),
        expect: () => [
          const QuotaLoading(),
          const QuotaError('Network error'),
        ],
      );

      blocTest<QuotaBloc, QuotaState>(
        'emits [QuotaLoading, QuotaError] when unauthorized',
        build: () {
          when(mockGetQuotaUseCase(NoParams()))
              .thenAnswer((_) async => const Left(ServerFailure('Unauthorized', 401)));
          return bloc;
        },
        act: (bloc) => bloc.add(const LoadQuotaEvent()),
        expect: () => [
          const QuotaLoading(),
          const QuotaError('Unauthorized'),
        ],
      );
    });

    group('RefreshQuotaEvent', () {
      blocTest<QuotaBloc, QuotaState>(
        'triggers LoadQuotaEvent when refresh is requested',
        build: () {
          when(mockGetQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const RefreshQuotaEvent()),
        expect: () => [
          const QuotaLoading(),
          QuotaLoaded(testQuota),
        ],
      );

      blocTest<QuotaBloc, QuotaState>(
        'can refresh from loaded state',
        seed: () => QuotaLoaded(testQuota),
        build: () {
          final updatedQuota = AnalysisQuota(
            totalQuota: 100,
            usedQuota: 15, // More used quota
            remainingQuota: 85,
            resetDate: DateTime.parse('2023-02-01T00:00:00.000Z'),
            planType: 'Premium',
            isUnlimited: false,
          );
          when(mockGetQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(updatedQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const RefreshQuotaEvent()),
        expect: () => [
          const QuotaLoading(),
          QuotaLoaded(AnalysisQuota(
            totalQuota: 100,
            usedQuota: 15,
            remainingQuota: 85,
            resetDate: DateTime.parse('2023-02-01T00:00:00.000Z'),
            planType: 'Premium',
            isUnlimited: false,
          )),
        ],
      );
    });

    group('Multiple events', () {
      blocTest<QuotaBloc, QuotaState>(
        'handles multiple load events correctly',
        build: () {
          when(mockGetQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota));
          return bloc;
        },
        act: (bloc) {
          bloc.add(const LoadQuotaEvent());
          bloc.add(const LoadQuotaEvent());
        },
        expect: () => [
          const QuotaLoading(),
          QuotaLoaded(testQuota),
          const QuotaLoading(),
          QuotaLoaded(testQuota),
        ],
      );
    });
  });
}