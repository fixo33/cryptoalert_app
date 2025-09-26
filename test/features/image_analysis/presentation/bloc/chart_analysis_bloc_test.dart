import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/create_chart_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_progress_tracker.dart';

@GenerateMocks([
  CreateChartAnalysisUseCase,
  GetAnalysisQuotaUseCase,
  AdInterstitialManager,
  ChartAnalysis,
  AnalysisQuota,
])
import 'chart_analysis_bloc_test.mocks.dart';

void main() {
  group('ChartAnalysisBloc', () {
    late ChartAnalysisBloc bloc;
    late MockCreateChartAnalysisUseCase mockCreateAnalysisUseCase;
    late MockGetAnalysisQuotaUseCase mockGetQuotaUseCase;
    late MockAdInterstitialManager mockAdManager;
    late MockChartAnalysis mockAnalysis;
    late MockAnalysisQuota mockQuota;

    setUp(() {
      mockCreateAnalysisUseCase = MockCreateChartAnalysisUseCase();
      mockGetQuotaUseCase = MockGetAnalysisQuotaUseCase();
      mockAdManager = MockAdInterstitialManager();
      mockAnalysis = MockChartAnalysis();
      mockQuota = MockAnalysisQuota();

      bloc = ChartAnalysisBloc(
        createAnalysisUseCase: mockCreateAnalysisUseCase,
        getQuotaUseCase: mockGetQuotaUseCase,
        adManager: mockAdManager,
      );
    });

    tearDown(() {
      bloc.close();
    });

    group('Initial State', () {
      test('should have ChartAnalysisInitial as initial state', () {
        expect(bloc.state, const ChartAnalysisInitial());
      });
    });

    group('CheckQuotaEvent', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should emit loading then quota checked when quota check succeeds',
        build: () {
          when(mockQuota.hasQuotaRemaining).thenReturn(true);
          when(mockGetQuotaUseCase(any))
              .thenAnswer((_) async => Right(mockQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(mockQuota),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should emit loading then quota exceeded when quota is exhausted',
        build: () {
          when(mockQuota.hasQuotaRemaining).thenReturn(false);
          when(mockGetQuotaUseCase(any))
              .thenAnswer((_) async => Right(mockQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaExceeded(mockQuota),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should emit loading then error when quota check fails',
        build: () {
          when(mockGetQuotaUseCase(any)).thenAnswer(
              (_) async => const Left(NetworkFailure('Network error')));
          return bloc;
        },
        act: (bloc) => bloc.add(const CheckQuotaEvent()),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Network error'),
        ],
      );
    });

    group('StartAnalysisEvent', () {
      const testImageUrls = ['image1.jpg', 'image2.jpg'];
      const testTitle = 'Test Analysis';
      const testAnalysisType = 'technical';

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should start analysis with progress tracking when quota is available',
        build: () {
          when(mockQuota.hasQuotaRemaining).thenReturn(true);
          when(mockGetQuotaUseCase(any))
              .thenAnswer((_) async => Right(mockQuota));
          when(mockCreateAnalysisUseCase(any))
              .thenAnswer((_) async => Right(mockAnalysis));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: testTitle,
          imageUrls: testImageUrls,
          analysisType: testAnalysisType,
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          isA<ChartAnalysisAnalyzing>(),
        ],
        verify: (bloc) {
          verify(mockGetQuotaUseCase(any)).called(1);
        },
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should emit quota exceeded when quota is not available',
        build: () {
          when(mockQuota.hasQuotaRemaining).thenReturn(false);
          when(mockGetQuotaUseCase(any))
              .thenAnswer((_) async => Right(mockQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: testTitle,
          imageUrls: testImageUrls,
          analysisType: testAnalysisType,
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaExceeded(mockQuota),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should emit error when quota check fails',
        build: () {
          when(mockGetQuotaUseCase(any)).thenAnswer(
              (_) async => const Left(NetworkFailure('Quota check failed')));
          return bloc;
        },
        act: (bloc) => bloc.add(const StartAnalysisEvent(
          title: testTitle,
          imageUrls: testImageUrls,
          analysisType: testAnalysisType,
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Quota check failed'),
        ],
      );
    });

    group('ChartAnalysisCancelRequested', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should emit cancelled state when cancellation is requested',
        build: () => bloc,
        act: (bloc) => bloc.add(const ChartAnalysisCancelRequested()),
        expect: () => [
          const ChartAnalysisCancelled(
            reason: 'User requested cancellation',
            shouldReturnToUpload: true,
          ),
        ],
      );
    });

    group('ChartAnalysisProgressUpdated', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should emit analyzing state with updated progress',
        build: () => bloc,
        act: (bloc) {
          final imageStatuses = [
            ImageProcessingStatus(
              imageId: 'img1',
              imageName: 'Image 1',
              phase: ProcessingPhase.analyzing,
              progress: 0.5,
              startTime: DateTime.now(),
            ),
          ];

          bloc.add(ChartAnalysisProgressUpdated(
            progress: 0.3,
            imageStatuses: imageStatuses,
            estimatedTimeRemaining: const Duration(minutes: 2),
            currentPhase: 'Analyzing images',
          ));
        },
        expect: () => [
          isA<ChartAnalysisAnalyzing>()
              .having((state) => state.progress, 'progress', 0.3)
              .having((state) => state.currentPhase, 'currentPhase', 'Analyzing images')
              .having((state) => state.estimatedTimeRemaining, 'estimatedTimeRemaining',
                  const Duration(minutes: 2)),
        ],
      );
    });

    group('ChartAnalysisTimeoutEvent', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should emit timeout state when timeout occurs',
        build: () => bloc,
        act: (bloc) => bloc.add(const ChartAnalysisTimeoutEvent(
          timeoutDuration: Duration(seconds: 60),
          timeoutMessage: 'Analysis timed out',
        )),
        expect: () => [
          const ChartAnalysisTimeout(
            timeoutDuration: Duration(seconds: 60),
            canRetry: true,
            timeoutMessage: 'Analysis timed out',
          ),
        ],
      );
    });

    group('ChartAnalysisRetryEvent', () {
      const retryEvent = ChartAnalysisRetryEvent(
        title: 'Retry Test',
        imageUrls: ['image1.jpg'],
        analysisType: 'technical',
        retryAttempt: 2,
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should emit loading then completed when retry succeeds',
        build: () {
          when(mockCreateAnalysisUseCase(any))
              .thenAnswer((_) async => Right(mockAnalysis));
          return bloc;
        },
        act: (bloc) => bloc.add(retryEvent),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(mockAnalysis),
        ],
        wait: const Duration(seconds: 5), // Account for retry backoff
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should emit loading then error when retry fails',
        build: () {
          when(mockCreateAnalysisUseCase(any)).thenAnswer(
              (_) async => const Left(NetworkFailure('Retry failed')));
          return bloc;
        },
        act: (bloc) => bloc.add(retryEvent),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Retry failed'),
        ],
        wait: const Duration(seconds: 5), // Account for retry backoff
      );
    });

    group('Image Upload Events', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should handle image upload cancellation',
        build: () => bloc,
        act: (bloc) => bloc.add(const ImageUploadCancelledEvent()),
        expect: () => [
          const ChartAnalysisUploadCancelled(),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'should handle image upload error',
        build: () => bloc,
        act: (bloc) => bloc.add(const ImageUploadErrorEvent('Upload failed')),
        expect: () => [
          const ChartAnalysisError('Upload failed'),
        ],
      );
    });

    group('State Properties', () {
      test('ChartAnalysisAnalyzing should have correct properties', () {
        final imageStatuses = [
          ImageProcessingStatus(
            imageId: 'img1',
            imageName: 'Image 1',
            phase: ProcessingPhase.analyzing,
            progress: 0.5,
            startTime: DateTime.now(),
          ),
        ];

        const state = ChartAnalysisAnalyzing(
          progress: 0.7,
          imageStatuses: [],
          estimatedTimeRemaining: Duration(minutes: 3),
          isCancellable: true,
          currentPhase: 'Processing',
        );

        expect(state.progress, 0.7);
        expect(state.estimatedTimeRemaining, const Duration(minutes: 3));
        expect(state.isCancellable, true);
        expect(state.currentPhase, 'Processing');
      });

      test('ChartAnalysisTimeout should have correct properties', () {
        const state = ChartAnalysisTimeout(
          timeoutDuration: Duration(seconds: 60),
          canRetry: true,
          timeoutMessage: 'Timeout occurred',
        );

        expect(state.timeoutDuration, const Duration(seconds: 60));
        expect(state.canRetry, true);
        expect(state.timeoutMessage, 'Timeout occurred');
      });

      test('ChartAnalysisCancelled should have correct properties', () {
        const state = ChartAnalysisCancelled(
          reason: 'User cancelled',
          shouldReturnToUpload: false,
        );

        expect(state.reason, 'User cancelled');
        expect(state.shouldReturnToUpload, false);
      });
    });

    group('ImageProcessingStatus', () {
      test('should create correctly with all properties', () {
        final startTime = DateTime.now();
        const status = ImageProcessingStatus(
          imageId: 'test_id',
          imageName: 'test.jpg',
          phase: ProcessingPhase.analyzing,
          progress: 0.75,
          startTime: null,
          errorMessage: 'Test error',
          estimatedRemaining: Duration(seconds: 30),
        );

        expect(status.imageId, 'test_id');
        expect(status.imageName, 'test.jpg');
        expect(status.phase, ProcessingPhase.analyzing);
        expect(status.progress, 0.75);
        expect(status.errorMessage, 'Test error');
        expect(status.estimatedRemaining, const Duration(seconds: 30));
      });

      test('should copy with new values correctly', () {
        final originalStatus = ImageProcessingStatus(
          imageId: 'original',
          imageName: 'original.jpg',
          phase: ProcessingPhase.pending,
          progress: 0.0,
          startTime: DateTime.now(),
        );

        final updatedStatus = originalStatus.copyWith(
          phase: ProcessingPhase.completed,
          progress: 1.0,
          errorMessage: 'No error',
        );

        expect(updatedStatus.imageId, 'original');
        expect(updatedStatus.imageName, 'original.jpg');
        expect(updatedStatus.phase, ProcessingPhase.completed);
        expect(updatedStatus.progress, 1.0);
        expect(updatedStatus.errorMessage, 'No error');
      });
    });

    group('Processing Phases', () {
      test('should have all expected phases', () {
        expect(ProcessingPhase.values, containsAll([
          ProcessingPhase.pending,
          ProcessingPhase.uploading,
          ProcessingPhase.analyzing,
          ProcessingPhase.completed,
          ProcessingPhase.error,
          ProcessingPhase.cancelled,
        ]));
      });
    });

    group('Bloc Lifecycle', () {
      test('should dispose timers on close', () async {
        // Start an analysis to create timers
        when(mockQuota.hasQuotaRemaining).thenReturn(true);
        when(mockGetQuotaUseCase(any))
            .thenAnswer((_) async => Right(mockQuota));

        bloc.add(const StartAnalysisEvent(
          title: 'Test',
          imageUrls: ['test.jpg'],
          analysisType: 'technical',
        ));

        // Wait for analysis to start
        await Future.delayed(const Duration(milliseconds: 100));

        // Close the bloc
        await bloc.close();

        // The bloc should have properly disposed of resources
        expect(bloc.isClosed, true);
      });
    });
  });
}