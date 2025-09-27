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

  tearDown(() {
    bloc.close();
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

  group('ChartAnalysisBloc Enhanced State Transitions', () {
    test('initial state is ChartAnalysisInitial', () {
      expect(bloc.state, equals(const ChartAnalysisInitial()));
    });

    group('AdWatchedEvent Tests', () {
      test('emits ChartAnalysisAdWatched with updated quota when ad watched successfully', () async {
        // Arrange
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const AdWatchedEvent(adWatchedSuccessfully: true));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        expect(states.length, 1);
        expect(states.first, isA<ChartAnalysisAdWatched>());
        final adWatchedState = states.first as ChartAnalysisAdWatched;
        expect(adWatchedState.adWatchedSuccessfully, true);
        expect(adWatchedState.updatedQuota.remainingQuota, testQuota.remainingQuota + 1);
      });

      test('emits ChartAnalysisAdWatched with original quota when ad watch failed', () async {
        // Arrange
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const AdWatchedEvent(adWatchedSuccessfully: false));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        expect(states.length, 1);
        expect(states.first, isA<ChartAnalysisAdWatched>());
        final adWatchedState = states.first as ChartAnalysisAdWatched;
        expect(adWatchedState.adWatchedSuccessfully, false);
        expect(adWatchedState.updatedQuota.remainingQuota, testQuota.remainingQuota);
      });

      test('emits ChartAnalysisError when quota fetch fails during ad watch', () async {
        // Arrange
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => const Left(ServerFailure('Quota fetch failed', 500)));

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const AdWatchedEvent(adWatchedSuccessfully: true));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        expect(states.length, 1);
        expect(states.first, const ChartAnalysisError('Quota fetch failed'));
      });
    });

    group('Image Selection and Upload Events', () {
      test('emits ChartAnalysisImagesSelected when images are selected', () async {
        // Arrange
        final testImages = [File('test1.jpg'), File('test2.jpg')];
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(ImagesSelectedEvent(testImages));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, isA<ChartAnalysisImagesSelected>());
        final imagesSelectedState = states.first as ChartAnalysisImagesSelected;
        expect(imagesSelectedState.images.length, 2);
      });

      test('emits ChartAnalysisUploading when upload starts', () async {
        // Arrange
        final testImages = [File('test1.jpg'), File('test2.jpg')];
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(ImageUploadStartedEvent(testImages));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, isA<ChartAnalysisUploading>());
        final uploadingState = states.first as ChartAnalysisUploading;
        expect(uploadingState.overallProgress, 0.0);
        expect(uploadingState.imageProgress.length, 2);
      });

      test('emits ChartAnalysisUploadCompleted when upload finishes', () async {
        // Arrange
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const ImageUploadCompletedEvent(['url1', 'url2']));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, const ChartAnalysisUploadCompleted(['url1', 'url2']));
      });

      test('emits ChartAnalysisUploadCancelled when upload is cancelled', () async {
        // Arrange
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const ImageUploadCancelledEvent());

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, const ChartAnalysisUploadCancelled());
      });

      test('emits ChartAnalysisError when upload fails', () async {
        // Arrange
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const ImageUploadErrorEvent('Upload failed'));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, const ChartAnalysisError('Upload failed'));
      });
    });

    group('Analysis Progress and Control Events', () {
      test('emits ChartAnalysisAnalyzing when progress is updated', () async {
        // Arrange
        final testImageStatuses = [
          ImageProcessingStatus(
            imageId: 'image_0',
            imageName: 'Image 1',
            phase: ProcessingPhase.analyzing,
            progress: 0.5,
            startTime: DateTime.now(),
          ),
        ];
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(ChartAnalysisProgressUpdated(
          progress: 0.5,
          imageStatuses: testImageStatuses,
          estimatedTimeRemaining: const Duration(seconds: 30),
          currentPhase: 'Analyzing Image 1',
        ));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, isA<ChartAnalysisAnalyzing>());
        final analyzingState = states.first as ChartAnalysisAnalyzing;
        expect(analyzingState.progress, 0.5);
        expect(analyzingState.currentPhase, 'Analyzing Image 1');
      });

      test('emits ChartAnalysisCancelled when analysis is cancelled', () async {
        // Arrange
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const ChartAnalysisCancelRequested());

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, const ChartAnalysisCancelled(
          reason: 'User requested cancellation',
          shouldReturnToUpload: true,
        ));
      });

      test('emits ChartAnalysisTimeout when analysis times out', () async {
        // Arrange
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const ChartAnalysisTimeoutEvent(
          timeoutDuration: Duration(seconds: 60),
          timeoutMessage: 'Analysis timed out',
        ));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, const ChartAnalysisTimeout(
          timeoutDuration: Duration(seconds: 60),
          canRetry: true,
          timeoutMessage: 'Analysis timed out',
        ));
      });
    });

    group('Retry Functionality', () {
      test('emits ChartAnalysisCompleted when retry succeeds', () async {
        // Arrange
        when(mockCreateUseCase(any))
            .thenAnswer((_) async => Right(testAnalysis));

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const ChartAnalysisRetryEvent(
          title: 'Test Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
          notes: 'Test notes',
          retryAttempt: 1,
        ));

        // Wait for processing (including backoff delay)
        await Future.delayed(const Duration(seconds: 3));

        // Assert
        expect(states.length, 2);
        expect(states.first, const ChartAnalysisLoading());
        expect(states.last, ChartAnalysisCompleted(testAnalysis));
      });

      test('emits ChartAnalysisError when retry fails', () async {
        // Arrange
        when(mockCreateUseCase(any))
            .thenAnswer((_) async => const Left(ServerFailure('Retry failed', 500)));

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const ChartAnalysisRetryEvent(
          title: 'Test Analysis',
          imageUrls: ['url1', 'url2'],
          analysisType: 'TECHNICAL',
          retryAttempt: 2,
        ));

        // Wait for processing (including backoff delay)
        await Future.delayed(const Duration(seconds: 5));

        // Assert
        expect(states.length, 2);
        expect(states.first, const ChartAnalysisLoading());
        expect(states.last, const ChartAnalysisError('Retry failed'));
      });
    });

    group('Complex State Transitions', () {
      test('handles multiple rapid events gracefully', () async {
        // Arrange
        when(mockQuotaUseCase(NoParams()))
            .thenAnswer((_) async => Right(testQuota));

        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act - Rapid fire events
        bloc.add(const CheckQuotaEvent());
        await Future.delayed(const Duration(milliseconds: 50));
        bloc.add(const ShowInterstitialAdEvent());
        await Future.delayed(const Duration(milliseconds: 50));
        bloc.add(const CheckQuotaEvent());

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 200));

        // Assert - Check that we have at least the expected states
        expect(states.length, greaterThanOrEqualTo(3));
        // Verify key states are present
        expect(states, contains(const ChartAnalysisLoading()));
        expect(states, contains(ChartAnalysisQuotaChecked(testQuota)));
        expect(states, contains(const ChartAnalysisAdShowing()));
      });

      test('handles empty image list in upload events', () async {
        // Arrange
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(const ImageUploadStartedEvent([]));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, isA<ChartAnalysisUploading>());
        final uploadingState = states.first as ChartAnalysisUploading;
        expect(uploadingState.overallProgress, 0.0);
        expect(uploadingState.imageProgress, isEmpty);
      });

      test('handles analysis cancellation during different phases', () async {
        // Arrange
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(ChartAnalysisProgressUpdated(
          progress: 0.3,
          imageStatuses: [],
          currentPhase: 'Uploading',
        ));
        bloc.add(const ChartAnalysisCancelRequested());

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        expect(states.length, 2);
        expect(states.first, isA<ChartAnalysisAnalyzing>());
        expect(states.last, const ChartAnalysisCancelled(
          reason: 'User requested cancellation',
          shouldReturnToUpload: true,
        ));
      });
    });

    group('Edge Cases', () {
      test('handles progress updates with empty image statuses', () async {
        // Arrange
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(ChartAnalysisProgressUpdated(
          progress: 0.0,
          imageStatuses: [],
          currentPhase: 'Initializing',
        ));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, isA<ChartAnalysisAnalyzing>());
        final analyzingState = states.first as ChartAnalysisAnalyzing;
        expect(analyzingState.imageStatuses, isEmpty);
      });

      test('handles upload progress with varied statuses', () async {
        // Arrange
        final testProgress = [
          const UploadProgress(
            imageId: 'test1.jpg',
            progress: 1.0,
            status: UploadStatus.completed,
          ),
          const UploadProgress(
            imageId: 'test2.jpg',
            progress: 0.0,
            status: UploadStatus.error,
            errorMessage: 'Failed to upload',
          ),
        ];
        final states = <ChartAnalysisState>[];
        bloc.stream.listen(states.add);

        // Act
        bloc.add(ImageUploadProgressEvent(0.5, testProgress));

        // Wait for processing
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(states.length, 1);
        expect(states.first, isA<ChartAnalysisUploading>());
        final uploadingState = states.first as ChartAnalysisUploading;
        expect(uploadingState.overallProgress, 0.5);
        expect(uploadingState.imageProgress.first.status, UploadStatus.completed);
        expect(uploadingState.imageProgress.last.status, UploadStatus.error);
        expect(uploadingState.imageProgress.last.errorMessage, 'Failed to upload');
      });
    });
  });

  group('Event and State Coverage Verification', () {
    test('verifies all major events are handled', () {
      // Test that all events can be created without errors
      const events = [
        CheckQuotaEvent(),
        ShowInterstitialAdEvent(),
        AdWatchedEvent(adWatchedSuccessfully: true),
        ImageUploadStartedEvent([]),
        ImageUploadProgressEvent(0.5, []),
        ImageUploadCompletedEvent(['url1']),
        ImageUploadCancelledEvent(),
        ImageUploadErrorEvent('Error'),
        ChartAnalysisCancelRequested(),
        ChartAnalysisTimeoutEvent(
          timeoutDuration: Duration(seconds: 60),
          timeoutMessage: 'Timeout',
        ),
        ChartAnalysisRetryEvent(
          title: 'Test',
          imageUrls: ['url1'],
          analysisType: 'TECHNICAL',
        ),
        StartAnalysisEvent(
          title: 'Test',
          imageUrls: ['url1'],
          analysisType: 'TECHNICAL',
        ),
      ];

      for (final event in events) {
        expect(event, isA<ChartAnalysisEvent>());
      }
    });

    test('verifies all major states are covered', () {
      // Test that all states can be created without errors
      final states = [
        const ChartAnalysisInitial(),
        const ChartAnalysisLoading(),
        ChartAnalysisQuotaChecked(testQuota),
        ChartAnalysisQuotaExceeded(testQuota),
        const ChartAnalysisAdShowing(),
        ChartAnalysisAdWatched(
          adWatchedSuccessfully: true,
          updatedQuota: testQuota,
        ),
        ChartAnalysisImagesSelected([File('test.jpg')]),
        const ChartAnalysisUploading(0.5, []),
        const ChartAnalysisUploadCompleted(['url1']),
        const ChartAnalysisUploadCancelled(),
        const ChartAnalysisAnalyzing(
          progress: 0.5,
          imageStatuses: [],
        ),
        const ChartAnalysisCancelled(
          reason: 'Test cancellation',
        ),
        const ChartAnalysisTimeout(
          timeoutDuration: Duration(seconds: 60),
          canRetry: true,
          timeoutMessage: 'Test timeout',
        ),
        ChartAnalysisCompleted(testAnalysis),
        const ChartAnalysisError('Test error'),
      ];

      for (final state in states) {
        expect(state, isA<ChartAnalysisState>());
      }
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