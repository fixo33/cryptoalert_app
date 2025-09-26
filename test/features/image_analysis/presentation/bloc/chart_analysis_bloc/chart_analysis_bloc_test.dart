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

  final testQuota = AnalysisQuota(
    totalQuota: 100,
    usedQuota: 10,
    remainingQuota: 90,
    resetDate: DateTime.parse('2023-02-01T00:00:00.000Z'),
    planType: 'Premium',
    isUnlimited: false,
  );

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

  group('ChartAnalysisBloc', () {
    test('initial state is ChartAnalysisInitial', () {
      expect(bloc.state, equals(const ChartAnalysisInitial()));
    });

    group('CheckQuotaEvent', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits [ChartAnalysisLoading, ChartAnalysisQuotaChecked] when quota check succeeds and has quota',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(testQuota),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits [ChartAnalysisLoading, ChartAnalysisQuotaExceeded] when quota is exceeded',
        build: () {
          final exceededQuota = testQuota.copyWith(remainingQuota: 0);
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(exceededQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaExceeded(testQuota.copyWith(remainingQuota: 0)),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits [ChartAnalysisLoading, ChartAnalysisError] when quota check fails',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => const Left(ServerFailure('Network error', 500)));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Network error'),
        ],
      );
    });

    group('ShowInterstitialAdEvent', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisAdShowing when ad event is triggered',
        build: () => bloc,
        act: (bloc) => bloc.add(const ShowInterstitialAdEvent()),
        expect: () => [
          const ChartAnalysisAdShowing(),
        ],
      );
    });

    group('StartAnalysisEvent', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits [ChartAnalysisLoading, ChartAnalysisCompleted] when analysis succeeds',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => Right(testAnalysis));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: 'Test Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
          notes: 'Test notes',
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(testAnalysis),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits [ChartAnalysisLoading, ChartAnalysisQuotaExceeded] when quota is exceeded',
        build: () {
          final exceededQuota = testQuota.copyWith(remainingQuota: 0);
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(exceededQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: 'Test Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaExceeded(exceededQuota),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits [ChartAnalysisLoading, ChartAnalysisError] when analysis fails',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => const Left(ServerFailure('Analysis failed', 500)));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: 'Test Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Analysis failed'),
        ],
      );
    });
  });
}

extension on AnalysisQuota {
  AnalysisQuota copyWith({
    int? totalQuota,
    int? usedQuota,
    int? remainingQuota,
    DateTime? resetDate,
    String? planType,
    bool? isUnlimited,
  }) {
    return AnalysisQuota(
      totalQuota: totalQuota ?? this.totalQuota,
      usedQuota: usedQuota ?? this.usedQuota,
      remainingQuota: remainingQuota ?? this.remainingQuota,
      resetDate: resetDate ?? this.resetDate,
      planType: planType ?? this.planType,
      isUnlimited: isUnlimited ?? this.isUnlimited,
    );
  }
}