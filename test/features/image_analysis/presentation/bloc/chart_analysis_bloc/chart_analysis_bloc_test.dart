import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_progress_tracker.dart';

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
      test('emits [ChartAnalysisLoading, ChartAnalysisQuotaChecked] when quota check succeeds and has quota', () async {
        // Arrange
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const CheckQuotaEvent());

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        expect(states, [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(testQuota),
        ]);
      });

      test('emits [ChartAnalysisLoading, ChartAnalysisQuotaExceeded] when quota is exceeded', () async {
        // Arrange
        final exceededQuota = testQuota.copyWith(remainingQuota: 0);
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(exceededQuota));

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const CheckQuotaEvent());

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        expect(states, [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaExceeded(exceededQuota),
        ]);
      });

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

    group('AdWatchedEvent', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisAdWatched with updated quota when ad watched successfully',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const AdWatchedEvent(adWatchedSuccessfully: true)),
        expect: () => [
          ChartAnalysisAdWatched(
            adWatchedSuccessfully: true,
            updatedQuota: testQuota.copyWith(remainingQuota: testQuota.remainingQuota + 1),
          ),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisAdWatched with original quota when ad watch failed',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota));
          return bloc;
        },
        act: (bloc) => bloc.add(const AdWatchedEvent(adWatchedSuccessfully: false)),
        expect: () => [
          ChartAnalysisAdWatched(
            adWatchedSuccessfully: false,
            updatedQuota: testQuota,
          ),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisError when quota fetch fails during ad watch',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => const Left(ServerFailure('Quota fetch failed', 500)));
          return bloc;
        },
        act: (bloc) => bloc.add(const AdWatchedEvent(adWatchedSuccessfully: true)),
        expect: () => [
          const ChartAnalysisError('Quota fetch failed'),
        ],
      );
    });

    group('ImagesSelectedEvent', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisImagesSelected when images are selected',
        build: () => bloc,
        act: (bloc) {
          final testImages = [File('test1.jpg'), File('test2.jpg')];
          bloc.add(ImagesSelectedEvent(testImages));
        },
        expect: () => [
          ChartAnalysisImagesSelected([File('test1.jpg'), File('test2.jpg')]),
        ],
      );
    });

    group('Image Upload Events', () {
      final testImages = [File('test1.jpg'), File('test2.jpg')];
      final testProgress = [
        const UploadProgress(
          imageId: 'test1.jpg',
          progress: 0.5,
          status: UploadStatus.uploading,
        ),
        const UploadProgress(
          imageId: 'test2.jpg',
          progress: 0.0,
          status: UploadStatus.pending,
        ),
      ];

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisUploading when upload starts',
        build: () => bloc,
        act: (bloc) => bloc.add(ImageUploadStartedEvent(testImages)),
        expect: () => [
          isA<ChartAnalysisUploading>()
              .having((state) => state.overallProgress, 'overallProgress', 0.0)
              .having((state) => state.imageProgress.length, 'imageProgress length', 2)
              .having((state) => state.imageProgress.first.status, 'first image status', UploadStatus.pending),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisUploading with updated progress',
        build: () => bloc,
        act: (bloc) => bloc.add(ImageUploadProgressEvent(0.5, testProgress)),
        expect: () => [
          ChartAnalysisUploading(0.5, testProgress),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisUploadCompleted when upload finishes',
        build: () => bloc,
        act: (bloc) => bloc.add(const ImageUploadCompletedEvent(['url1', 'url2'])),
        expect: () => [
          const ChartAnalysisUploadCompleted(['url1', 'url2']),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisUploadCancelled when upload is cancelled',
        build: () => bloc,
        act: (bloc) => bloc.add(const ImageUploadCancelledEvent()),
        expect: () => [
          const ChartAnalysisUploadCancelled(),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisError when upload fails',
        build: () => bloc,
        act: (bloc) => bloc.add(const ImageUploadErrorEvent('Upload failed')),
        expect: () => [
          const ChartAnalysisError('Upload failed'),
        ],
      );
    });

    group('Analysis Progress Events', () {
      final testImageStatuses = [
        ImageProcessingStatus(
          imageId: 'image_0',
          imageName: 'Image 1',
          phase: ProcessingPhase.analyzing,
          progress: 0.5,
          startTime: DateTime.now(),
        ),
        ImageProcessingStatus(
          imageId: 'image_1',
          imageName: 'Image 2',
          phase: ProcessingPhase.pending,
          progress: 0.0,
          startTime: DateTime.now(),
        ),
      ];

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisAnalyzing when progress is updated',
        build: () => bloc,
        act: (bloc) => bloc.add(ChartAnalysisProgressUpdated(
          progress: 0.5,
          imageStatuses: testImageStatuses,
          estimatedTimeRemaining: const Duration(seconds: 30),
          currentPhase: 'Analyzing Image 1',
        )),
        expect: () => [
          ChartAnalysisAnalyzing(
            progress: 0.5,
            imageStatuses: testImageStatuses,
            estimatedTimeRemaining: const Duration(seconds: 30),
            currentPhase: 'Analyzing Image 1',
          ),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisCancelled when analysis is cancelled',
        build: () => bloc,
        act: (bloc) => bloc.add(const ChartAnalysisCancelRequested()),
        expect: () => [
          const ChartAnalysisCancelled(
            reason: 'User requested cancellation',
            shouldReturnToUpload: true,
          ),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits ChartAnalysisTimeout when analysis times out',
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
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits [ChartAnalysisLoading, ChartAnalysisCompleted] when retry succeeds',
        build: () {
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => Right(testAnalysis));
          return bloc;
        },
        act: (bloc) => bloc.add(const ChartAnalysisRetryEvent(
          title: 'Test Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
          notes: 'Test notes',
          retryAttempt: 1,
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(testAnalysis),
        ],
        wait: const Duration(seconds: 3), // Account for backoff delay
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'emits [ChartAnalysisLoading, ChartAnalysisError] when retry fails',
        build: () {
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => const Left(ServerFailure('Retry failed', 500)));
          return bloc;
        },
        act: (bloc) => bloc.add(const ChartAnalysisRetryEvent(
          title: 'Test Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
          retryAttempt: 2,
        )),
        expect: () => [
          const ChartAnalysisLoading(),
          const ChartAnalysisError('Retry failed'),
        ],
        wait: const Duration(seconds: 5), // Account for longer backoff delay
      );
    });

    group('Complex State Transitions', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles quota check -> ad watching -> analysis start flow',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota.copyWith(remainingQuota: 0)))
              .thenAnswer((_) async => Right(testQuota.copyWith(remainingQuota: 1)));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => Right(testAnalysis));
          return bloc;
        },
        act: (bloc) {
          bloc.add(const CheckQuotaEvent());
          bloc.add(const AdWatchedEvent(adWatchedSuccessfully: true));
          bloc.add(const StartAnalysisEvent(
            title: 'Test Analysis',
            imageUrls: ['url1', 'url2'],
            analysisType: 'TECHNICAL',
          ));
        },
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaExceeded(testQuota.copyWith(remainingQuota: 0)),
          ChartAnalysisAdWatched(
            adWatchedSuccessfully: true,
            updatedQuota: testQuota.copyWith(remainingQuota: 1),
          ),
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(testAnalysis),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles upload flow -> analysis start -> completion',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota));
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => Right(testAnalysis));
          return bloc;
        },
        act: (bloc) {
          final testImages = [File('test1.jpg'), File('test2.jpg')];
          bloc.add(ImagesSelectedEvent(testImages));
          bloc.add(ImageUploadStartedEvent(testImages));
          bloc.add(const ImageUploadCompletedEvent(['url1', 'url2']));
          bloc.add(const StartAnalysisEvent(
            title: 'Test Analysis',
            imageUrls: ['url1', 'url2'],
            analysisType: 'TECHNICAL',
          ));
        },
        expect: () => [
          ChartAnalysisImagesSelected([File('test1.jpg'), File('test2.jpg')]),
          isA<ChartAnalysisUploading>(),
          const ChartAnalysisUploadCompleted(['url1', 'url2']),
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(testAnalysis),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles analysis timeout -> retry -> success flow',
        build: () {
          when(mockCreateUseCase(any))
              .thenAnswer((_) async => Right(testAnalysis));
          return bloc;
        },
        act: (bloc) {
          bloc.add(const ChartAnalysisTimeoutEvent(
            timeoutDuration: Duration(seconds: 60),
            timeoutMessage: 'Analysis timed out',
          ));
          bloc.add(const ChartAnalysisRetryEvent(
            title: 'Test Analysis',
            imageUrls: ['url1', 'url2'],
            analysisType: 'TECHNICAL',
            retryAttempt: 1,
          ));
        },
        expect: () => [
          const ChartAnalysisTimeout(
            timeoutDuration: Duration(seconds: 60),
            canRetry: true,
            timeoutMessage: 'Analysis timed out',
          ),
          const ChartAnalysisLoading(),
          ChartAnalysisCompleted(testAnalysis),
        ],
        wait: const Duration(seconds: 3),
      );
    });

    group('Edge Cases', () {
      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles multiple rapid events gracefully',
        build: () {
          when(mockQuotaUseCase(NoParams()))
              .thenAnswer((_) async => Right(testQuota));
          return bloc;
        },
        act: (bloc) {
          // Rapid fire events
          bloc.add(const CheckQuotaEvent());
          bloc.add(const ShowInterstitialAdEvent());
          bloc.add(const CheckQuotaEvent());
        },
        expect: () => [
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(testQuota),
          const ChartAnalysisAdShowing(),
          const ChartAnalysisLoading(),
          ChartAnalysisQuotaChecked(testQuota),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles empty image list in upload events',
        build: () => bloc,
        act: (bloc) => bloc.add(const ImageUploadStartedEvent([])),
        expect: () => [
          const ChartAnalysisUploading(0.0, []),
        ],
      );

      blocTest<ChartAnalysisBloc, ChartAnalysisState>(
        'handles analysis cancellation during different phases',
        build: () => bloc,
        act: (bloc) {
          bloc.add(ChartAnalysisProgressUpdated(
            progress: 0.3,
            imageStatuses: [],
            currentPhase: 'Uploading',
          ));
          bloc.add(const ChartAnalysisCancelRequested());
        },
        expect: () => [
          const ChartAnalysisAnalyzing(
            progress: 0.3,
            imageStatuses: [],
            currentPhase: 'Uploading',
          ),
          const ChartAnalysisCancelled(
            reason: 'User requested cancellation',
            shouldReturnToUpload: true,
          ),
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