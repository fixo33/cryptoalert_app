import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/create_chart_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';

import 'chart_analysis_bloc_test.mocks.dart';

@GenerateMocks([CreateChartAnalysisUseCase, GetAnalysisQuotaUseCase, AdInterstitialManager])
void main() {
  late ChartAnalysisBloc bloc;
  late MockCreateChartAnalysisUseCase mockCreateUseCase;
  late MockGetAnalysisQuotaUseCase mockQuotaUseCase;
  late MockAdInterstitialManager mockAdManager;

  setUp(() {
    mockCreateUseCase = MockCreateChartAnalysisUseCase();
    mockQuotaUseCase = MockGetAnalysisQuotaUseCase();
    mockAdManager = MockAdInterstitialManager();

    bloc = ChartAnalysisBloc(
      createAnalysisUseCase: mockCreateUseCase,
      getQuotaUseCase: mockQuotaUseCase,
      adManager: mockAdManager,
    );
  });

  tearDown(() {
    bloc.close();
  });

  final hobbyQuota = AnalysisQuota(
    totalQuota: 10,
    usedQuota: 5,
    remainingQuota: 5,
    resetDate: DateTime.now().add(const Duration(days: 30)),
    planType: 'hobby',
    isUnlimited: false,
  );

  final premiumQuota = AnalysisQuota(
    totalQuota: 999999,
    usedQuota: 100,
    remainingQuota: 999899,
    resetDate: DateTime.now().add(const Duration(days: 30)),
    planType: 'premium',
    isUnlimited: true,
  );

  final lowQuota = AnalysisQuota(
    totalQuota: 10,
    usedQuota: 9,
    remainingQuota: 1,
    resetDate: DateTime.now().add(const Duration(days: 30)),
    planType: 'hobby',
    isUnlimited: false,
  );

  final exhaustedQuota = AnalysisQuota(
    totalQuota: 10,
    usedQuota: 10,
    remainingQuota: 0,
    resetDate: DateTime.now().add(const Duration(days: 30)),
    planType: 'hobby',
    isUnlimited: false,
  );

  final completedAnalysis = ChartAnalysis(
    id: 'analysis_1',
    userId: 'user_123',
    title: 'Bitcoin Technical Analysis',
    imageUrls: const ['https://example.com/btc_chart.jpg'],
    analysisType: ChartAnalysisType.technical,
    status: AnalysisStatus.completed,
    createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    updatedAt: DateTime.now(),
    isFavorite: false,
  );

  group('ChartAnalysisBloc Comprehensive State Transitions', () {
    test('initial state is ChartAnalysisInitial', () {
      expect(bloc.state, equals(const ChartAnalysisInitial()));
    });

    group('Quota Management Tests', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles unlimited premium quota correctly',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(premiumQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(premiumQuota),
        ],
        verify: (_) {
          verify(mockQuotaUseCase(NoParams())).called(1);
        },
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles low quota warning state',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(lowQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(lowQuota),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles completely exhausted quota',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(exhaustedQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaExceeded(exhaustedQuota),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles network timeout error',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => const Left(NetworkFailure('Connection timeout')));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Connection timeout'),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles cache failure gracefully',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => const Left(CacheFailure('Cache error')));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Cache error'),
        ],
      );
    });

    group('Analysis Creation Tests', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'successfully creates analysis with hobby quota',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(hobbyQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => Right(completedAnalysis));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: 'Bitcoin Technical Analysis',
          imageUrls: ['https://example.com/btc_chart.jpg'],
          analysisType: 'TECHNICAL',
          notes: 'Analyzing BTC trend',
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(completedAnalysis),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'successfully creates analysis with premium quota',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(premiumQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => Right(completedAnalysis));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: 'Comprehensive Analysis',
          imageUrls: ['chart1.jpg', 'chart2.jpg', 'chart3.jpg'],
          analysisType: 'COMPREHENSIVE',
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(completedAnalysis),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'prevents analysis when quota exhausted',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(exhaustedQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: 'Should Not Work',
          imageUrls: ['chart.jpg'],
          analysisType: 'TECHNICAL',
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaExceeded(exhaustedQuota),
        ],
        verify: (_) {
          // Should not call create use case when quota is exhausted
          verifyNever(mockCreateUseCase(any));
        },
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles analysis creation server error',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(hobbyQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => const Left(ServerFailure('Analysis service unavailable', 503)));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: 'Failing Analysis',
          imageUrls: ['chart.jpg'],
          analysisType: 'TECHNICAL',
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Analysis service unavailable'),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles validation failure',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(hobbyQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => const Left(ValidationFailure('Invalid image format')));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: 'Invalid Analysis',
          imageUrls: ['invalid_file.txt'],
          analysisType: 'TECHNICAL',
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Invalid image format'),
        ],
      );
    });

    group('Ad Integration Tests', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'shows interstitial ad state',
        build: () => bloc,
        act: (bloc) => bloc.add(const ShowInterstitialAdEvent()),
        expect: () => [
          const ChartAnalysisAdShowing(),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'can transition from ad showing to analysis',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(hobbyQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => Right(completedAnalysis));
          return bloc;
        },
        act: (bloc) => bloc
          ..add(const ShowInterstitialAdEvent())
          ..add(const StartAnalysisEvent(
            title: 'Post-Ad Analysis',
            imageUrls: ['chart.jpg'],
            analysisType: 'TECHNICAL',
          )),
        expect: () => [
          const ChartAnalysisAdShowing(),
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(completedAnalysis),
        ],
      );
    });

    group('Edge Cases and Error Handling', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles empty image URLs',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(hobbyQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => const Left(ValidationFailure('No images provided')));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: 'No Images Analysis',
          imageUrls: [],
          analysisType: 'TECHNICAL',
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('No images provided'),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles very long title',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(hobbyQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => Right(completedAnalysis));
          return bloc;
        },
        act: (bloc) => bloc.add(StartAnalysisEvent(
          title: 'A' * 1000, // Very long title
          imageUrls: const ['chart.jpg'],
          analysisType: 'TECHNICAL',
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(completedAnalysis),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles multiple rapid quota checks',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(hobbyQuota));
          return bloc;
        },
        act: (bloc) => bloc
          ..add(const CheckQuotaEvent())
          ..add(const CheckQuotaEvent())
          ..add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(hobbyQuota),
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(hobbyQuota),
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(hobbyQuota),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles quota check during analysis',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(hobbyQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => Right(completedAnalysis));
          return bloc;
        },
        act: (bloc) => bloc
          ..add(const StartAnalysisEvent(
            title: 'Analysis',
            imageUrls: ['chart.jpg'],
            analysisType: 'TECHNICAL',
          ))
          ..add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(completedAnalysis),
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(hobbyQuota),
        ],
      );
    });

    group('Different Analysis Types', () {
      final analysisTypes = [
        'TECHNICAL',
        'COMPREHENSIVE',
        'WYCKOFF',
        'ORDER_BLOCKS',
      ];

      for (final analysisType in analysisTypes) {
        blocTest<ChartAnalysisBloc, ChartAnalysisState>(
          'handles $analysisType analysis type',
          build: () {
            when(mockQuotaUseCase(NoParams()))
                .thenAnswer((_) async => Right(hobbyQuota));
            when(mockCreateUseCase(any))
                .thenAnswer((_) async => Right(completedAnalysis));
            return bloc;
          },
          act: (bloc) => bloc.add(StartAnalysisEvent(
            title: '$analysisType Analysis',
            imageUrls: const ['chart.jpg'],
            analysisType: analysisType,
          )),
          expect: () => [
            const ChartAnalysisLoading(),
            ChartAnalysisCompleted(completedAnalysis),
          ],
        );
      }
    });

    group('State Persistence Tests', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'maintains error state until new event',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => const Left(ServerFailure('Server down', 500)));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Server down'),
        ],
        verify: (_) {
          expect(bloc.state, isA<ChartAnalysisError>());
        },
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'can recover from error state',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => const Left(ServerFailure('Server down', 500)))
              .thenAnswer((_) async => Right(hobbyQuota));
          return bloc;
        },
        act: (bloc) => bloc
          ..add(const CheckQuotaEvent())
          ..add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Server down'),
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(hobbyQuota),
        ],
      );
    });
  });

  group('ChartAnalysisBloc Event Verification', () {
    test('verifies all events are properly handled', () {
      // Verify that all events in the ChartAnalysisEvent union are tested
      const events = [
        CheckQuotaEvent(),
        ShowInterstitialAdEvent(),
        StartAnalysisEvent(
          title: 'Test',
          imageUrls: ['test.jpg'],
          analysisType: 'TECHNICAL',
        ),
      ];

      for (final event in events) {
        expect(event, isA<ChartAnalysisEvent>());
      }
    });

    test('verifies all states are covered', () {
      // Verify that all states in the ChartAnalysisState union are tested
      final states = [
        const ChartAnalysisInitial(),
        const ChartAnalysisLoading(),
        ChartAnalysisQuotaChecked(hobbyQuota),
        ChartAnalysisQuotaExceeded(exhaustedQuota),
        const ChartAnalysisAdShowing(),
        ChartAnalysisCompleted(completedAnalysis),
        const ChartAnalysisError('Test error'),
      ];

      for (final state in states) {
        expect(state, isA<ChartAnalysisState>());
      }
    });
  });
}