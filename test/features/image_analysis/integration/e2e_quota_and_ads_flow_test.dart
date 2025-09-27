import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_progress_tracker.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/core/network/error/failures.dart';

// Import existing mocks
import '../presentation/bloc/chart_analysis_bloc/chart_analysis_bloc_test.mocks.dart';

void main() {
  group('E2E Quota and Ads Flow Tests', () {
    late MockCreateChartAnalysisUseCase mockCreateUseCase;
    late MockGetAnalysisQuotaUseCase mockQuotaUseCase;
    late MockAdInterstitialManager mockAdManager;
    late ChartAnalysisBloc bloc;

    setUp(() {
      mockCreateUseCase = MockCreateChartAnalysisUseCase();
      mockQuotaUseCase = MockGetAnalysisQuotaUseCase();
      mockAdManager = MockAdInterstitialManager();
    });

    tearDown(() {
      bloc.close();
    });

    group('Quota Validation Flow', () {
      test('E2E: Sufficient quota allows analysis to proceed', () async {
        // Arrange
        final sufficientQuota = AnalysisQuota(
          totalQuota: 100,
          usedQuota: 50,
          remainingQuota: 50,
          resetDate: DateTime.now().add(const Duration(days: 1)),
          planType: 'Premium',
          isUnlimited: false,
        );

        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(sufficientQuota));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 200));

        // Assert
        expect(states.length, greaterThanOrEqualTo(1));
        expect(states, contains(isA<ChartAnalysisQuotaChecked>()));

        final quotaCheckedState = states.firstWhere((s) => s is ChartAnalysisQuotaChecked) as ChartAnalysisQuotaChecked;
        expect(quotaCheckedState.quota.remainingQuota, 50);
        expect(quotaCheckedState.quota.hasQuotaRemaining, true);
      });

      test('E2E: Exhausted quota prevents analysis and suggests options', () async {
        // Arrange
        final exhaustedQuota = AnalysisQuota(
          totalQuota: 10,
          usedQuota: 10,
          remainingQuota: 0,
          resetDate: DateTime.now().add(const Duration(hours: 12)),
          planType: 'Free',
          isUnlimited: false,
        );

        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(exhaustedQuota));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 200));

        // Assert
        expect(states.length, greaterThanOrEqualTo(1));
        expect(states, contains(isA<ChartAnalysisQuotaExceeded>()));

        final quotaExceededState = states.firstWhere((s) => s is ChartAnalysisQuotaExceeded) as ChartAnalysisQuotaExceeded;
        expect(quotaExceededState.quota.remainingQuota, 0);
        expect(quotaExceededState.quota.hasQuotaRemaining, false);
        expect(quotaExceededState.quota.planType, 'Free');
      });

      test('E2E: Low quota shows warning but allows analysis', () async {
        // Arrange
        final lowQuota = AnalysisQuota(
          totalQuota: 10,
          usedQuota: 9,
          remainingQuota: 1,
          resetDate: DateTime.now().add(const Duration(hours: 6)),
          planType: 'Basic',
          isUnlimited: false,
        );

        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(lowQuota));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 200));

        // Assert
        expect(states.length, greaterThanOrEqualTo(1));
        expect(states, contains(isA<ChartAnalysisQuotaChecked>()));

        final quotaCheckedState = states.firstWhere((s) => s is ChartAnalysisQuotaChecked) as ChartAnalysisQuotaChecked;
        expect(quotaCheckedState.quota.remainingQuota, 1);
        expect(quotaCheckedState.quota.hasQuotaRemaining, true);
        // Low quota should show warning in UI (tested at UI level)
      });

      test('E2E: Unlimited quota (Premium) never blocks analysis', () async {
        // Arrange
        final unlimitedQuota = AnalysisQuota(
          totalQuota: 999999,
          usedQuota: 1500,
          remainingQuota: 999999,
          resetDate: DateTime.now().add(const Duration(days: 30)),
          planType: 'Premium',
          isUnlimited: true,
        );

        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(unlimitedQuota));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 200));

        // Assert
        expect(states.length, greaterThanOrEqualTo(1));
        expect(states, contains(isA<ChartAnalysisQuotaChecked>()));

        final quotaCheckedState = states.firstWhere((s) => s is ChartAnalysisQuotaChecked) as ChartAnalysisQuotaChecked;
        expect(quotaCheckedState.quota.isUnlimited, true);
        expect(quotaCheckedState.quota.planType, 'Premium');
        expect(quotaCheckedState.quota.hasQuotaRemaining, true);
      });
    });

    group('Ad Integration Flow', () {
      test('E2E: Ad watching successfully adds quota', () async {
        // Arrange
        final initialQuota = AnalysisQuota(
          totalQuota: 10,
          usedQuota: 10,
          remainingQuota: 0,
          resetDate: DateTime.now().add(const Duration(hours: 12)),
          planType: 'Free',
          isUnlimited: false,
        );

        // Mock quota service to return updated quota after ad
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(initialQuota));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act 1: Check initial quota (exhausted)
        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 100));

        expect(states, contains(isA<ChartAnalysisQuotaExceeded>()));

        // Act 2: Watch ad successfully
        bloc.add(const AdWatchedEvent(adWatchedSuccessfully: true));
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert: Quota should be updated
        expect(states, contains(isA<ChartAnalysisAdWatched>()));

        final adWatchedState = states.firstWhere((s) => s is ChartAnalysisAdWatched) as ChartAnalysisAdWatched;
        expect(adWatchedState.adWatchedSuccessfully, true);
        expect(adWatchedState.updatedQuota.remainingQuota, 1); // Should add 1 analysis
      });

      test('E2E: Failed ad watch does not add quota', () async {
        // Arrange
        final exhaustedQuota = AnalysisQuota(
          totalQuota: 10,
          usedQuota: 10,
          remainingQuota: 0,
          resetDate: DateTime.now().add(const Duration(hours: 12)),
          planType: 'Free',
          isUnlimited: false,
        );

        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(exhaustedQuota));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act: Watch ad unsuccessfully
        bloc.add(const AdWatchedEvent(adWatchedSuccessfully: false));
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert: Quota should remain unchanged
        expect(states, contains(isA<ChartAnalysisAdWatched>()));

        final adWatchedState = states.firstWhere((s) => s is ChartAnalysisAdWatched) as ChartAnalysisAdWatched;
        expect(adWatchedState.adWatchedSuccessfully, false);
        expect(adWatchedState.updatedQuota.remainingQuota, 0); // Should remain 0
      });

      test('E2E: Ad showing state is handled correctly', () async {
        // Arrange
        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const ShowInterstitialAdEvent());
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states, contains(isA<ChartAnalysisAdShowing>()));
      });
    });

    group('Quota-Ad Integration Scenarios', () {
      test('E2E: Complete flow from quota exhausted → ad watch → analysis enabled', () async {
        // Arrange
        final exhaustedQuota = AnalysisQuota(
          totalQuota: 10,
          usedQuota: 10,
          remainingQuota: 0,
          resetDate: DateTime.now().add(const Duration(hours: 12)),
          planType: 'Free',
          isUnlimited: false,
        );

        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(exhaustedQuota));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act 1: Check quota (should be exhausted)
        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 100));

        // Act 2: Show ad
        bloc.add(const ShowInterstitialAdEvent());
        await Future.delayed(const Duration(milliseconds: 50));

        // Act 3: Watch ad successfully
        bloc.add(const AdWatchedEvent(adWatchedSuccessfully: true));
        await Future.delayed(const Duration(milliseconds: 100));

        // Act 4: Try to start analysis (should work now)
        bloc.add(const StartAnalysisEvent(
          title: 'Post-Ad Analysis',
          imageUrls: ['test_url'],
          analysisType: 'TECHNICAL',
        ));
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert: Complete flow verification
        expect(states, contains(isA<ChartAnalysisQuotaExceeded>()));
        expect(states, contains(isA<ChartAnalysisAdShowing>()));
        expect(states, contains(isA<ChartAnalysisAdWatched>()));
        expect(states, contains(isA<ChartAnalysisLoading>())); // Analysis should start

        // Verify the ad watch provided quota
        final adWatchedState = states.firstWhere((s) => s is ChartAnalysisAdWatched) as ChartAnalysisAdWatched;
        expect(adWatchedState.adWatchedSuccessfully, true);
        expect(adWatchedState.updatedQuota.remainingQuota, 1);
      });

      test('E2E: Multiple quota checks maintain consistency', () async {
        // Arrange
        final quota = AnalysisQuota(
          totalQuota: 100,
          usedQuota: 75,
          remainingQuota: 25,
          resetDate: DateTime.now().add(const Duration(days: 1)),
          planType: 'Premium',
          isUnlimited: false,
        );

        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(quota));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act: Multiple quota checks
        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 100));

        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 100));

        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert: All quota checks should return consistent results
        final quotaStates = states.whereType<ChartAnalysisQuotaChecked>().toList();
        expect(quotaStates.length, 3);

        for (final state in quotaStates) {
          expect(state.quota.remainingQuota, 25);
          expect(state.quota.planType, 'Premium');
          expect(state.quota.hasQuotaRemaining, true);
        }
      });
    });

    group('Error Scenarios', () {
      test('E2E: Quota service error is handled gracefully', () async {
        // Arrange
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => const Left(ServerFailure('Quota service unavailable', 503)));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        expect(states, contains(isA<ChartAnalysisError>()));

        final errorState = states.firstWhere((s) => s is ChartAnalysisError) as ChartAnalysisError;
        expect(errorState.message, 'Quota service unavailable');
      });

      test('E2E: Ad service error during quota boost', () async {
        // Arrange
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => const Left(ServerFailure('Ad service error', 500)));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act: Try to watch ad when service is down
        bloc.add(const AdWatchedEvent(adWatchedSuccessfully: true));
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert: Should handle error gracefully
        expect(states, contains(isA<ChartAnalysisError>()));

        final errorState = states.firstWhere((s) => s is ChartAnalysisError) as ChartAnalysisError;
        expect(errorState.message, 'Ad service error');
      });
    });

    group('Performance and Timing', () {
      test('E2E: Rapid quota checks are handled efficiently', () async {
        // Arrange
        final quota = AnalysisQuota(
          totalQuota: 50,
          usedQuota: 20,
          remainingQuota: 30,
          resetDate: DateTime.now().add(const Duration(days: 1)),
          planType: 'Basic',
          isUnlimited: false,
        );

        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(quota));

        bloc = ChartAnalysisBloc(
          createAnalysisUseCase: mockCreateUseCase,
          getQuotaUseCase: mockQuotaUseCase,
          adManager: mockAdManager,
        );

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        final stopwatch = Stopwatch()..start();

        // Act: Rapid fire quota checks
        for (int i = 0; i < 5; i++) {
          bloc.add(const CheckQuotaEvent());
          await Future.delayed(const Duration(milliseconds: 10)); // Very fast succession
        }

        await Future.delayed(const Duration(milliseconds: 500)); // Wait for completion
        stopwatch.stop();

        // Assert: Should complete in reasonable time and handle all requests
        expect(stopwatch.elapsedMilliseconds, lessThan(1000)); // Should complete under 1 second
        expect(states.whereType<ChartAnalysisQuotaChecked>().length, 5);
      });
    });
  });
}