import 'dart:io';
import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/core/service/analytics_service.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/create_chart_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/upload_and_analyze_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_progress_tracker.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';

part 'chart_analysis_event.dart';
part 'chart_analysis_state.dart';

class ChartAnalysisBloc extends Bloc<ChartAnalysisEvent, ChartAnalysisState> {
  final CreateChartAnalysisUseCase createAnalysisUseCase;
  final UploadAndAnalyzeUseCase uploadAndAnalyzeUseCase;
  final GetAnalysisQuotaUseCase getQuotaUseCase;
  final AdInterstitialManager adManager;
  final TokenRepository _tokenRepository;

  Timer? _timeoutTimer;
  Timer? _progressTimer;
  static const Duration _defaultTimeout = Duration(seconds: 60);

  ChartAnalysisBloc({
    required this.createAnalysisUseCase,
    required this.uploadAndAnalyzeUseCase,
    required this.getQuotaUseCase,
    required this.adManager,
    required TokenRepository tokenRepository,
  })  : _tokenRepository = tokenRepository,
        super(const ChartAnalysisInitial()) {

    on<CheckQuotaEvent>(_onCheckQuota);
    on<ShowInterstitialAdEvent>(_onShowInterstitialAd);
    on<AdWatchedEvent>(_onAdWatched);
    on<StartAnalysisEvent>(_onStartAnalysis);
    on<ImagesSelectedEvent>(_onImagesSelected);
    on<ImageUploadStartedEvent>(_onImageUploadStarted);
    on<ImageUploadProgressEvent>(_onImageUploadProgress);
    on<ImageUploadCompletedEvent>(_onImageUploadCompleted);
    on<ImageUploadCancelledEvent>(_onImageUploadCancelled);
    on<ImageUploadErrorEvent>(_onImageUploadError);

    // New event handlers
    on<ChartAnalysisCancelRequested>(_onCancelRequested);
    on<ChartAnalysisProgressUpdated>(_onProgressUpdated);
    on<ChartAnalysisTimeoutEvent>(_onTimeout);
    on<ChartAnalysisRetryEvent>(_onRetry);
  }

  @override
  Future<void> close() {
    _timeoutTimer?.cancel();
    _progressTimer?.cancel();
    return super.close();
  }

  Future<void> _onCheckQuota(
    CheckQuotaEvent event,
    Emitter<ChartAnalysisState> emit,
  ) async {
    emit(const ChartAnalysisLoading());

    final result = await getQuotaUseCase(NoParams());
    result.fold(
      (failure) => emit(ChartAnalysisError(failure.firstMessage)),
      (quota) async {
        if (!quota.hasQuotaRemaining) {
          final analytics = sl<AnalyticsService>();
          await analytics.logQuotaLimitReached(
            quota.planType,
            quota.usedQuota,
            quota.totalQuota
          );
          emit(ChartAnalysisQuotaExceeded(quota));
        } else {
          emit(ChartAnalysisQuotaChecked(quota));
        }
      },
    );
  }

  Future<void> _onShowInterstitialAd(
    ShowInterstitialAdEvent event,
    Emitter<ChartAnalysisState> emit,
  ) async {
    emit(const ChartAnalysisAdShowing());
  }

  Future<void> _onAdWatched(
    AdWatchedEvent event,
    Emitter<ChartAnalysisState> emit,
  ) async {
    if (event.adWatchedSuccessfully) {
      final quotaResult = await getQuotaUseCase(NoParams());
      quotaResult.fold(
        (failure) => emit(ChartAnalysisError(failure.firstMessage)),
        (quota) {
          final updatedQuota = AnalysisQuota(
            totalQuota: quota.totalQuota,
            usedQuota: quota.usedQuota,
            remainingQuota: quota.remainingQuota + 1,
            resetDate: quota.resetDate,
            planType: quota.planType,
            isUnlimited: quota.isUnlimited,
          );
          emit(ChartAnalysisAdWatched(
            adWatchedSuccessfully: true,
            updatedQuota: updatedQuota,
          ));
        },
      );
    } else {
      final quotaResult = await getQuotaUseCase(NoParams());
      quotaResult.fold(
        (failure) => emit(ChartAnalysisError(failure.firstMessage)),
        (quota) => emit(ChartAnalysisAdWatched(
          adWatchedSuccessfully: false,
          updatedQuota: quota,
        )),
      );
    }
  }

  Future<void> _onStartAnalysis(
    StartAnalysisEvent event,
    Emitter<ChartAnalysisState> emit,
  ) async {
    emit(const ChartAnalysisLoading());

    // First check if user is authenticated
    final token = await _tokenRepository.fetchToken();
    if (token == null || token.isEmpty) {
      emit(const ChartAnalysisError('Please log in to continue. Your session may have expired.'));
      return;
    }

    // Check quota
    final quotaResult = await getQuotaUseCase(NoParams());
    await quotaResult.fold(
      (failure) {
        emit(ChartAnalysisError(failure.firstMessage));
        return;
      },
      (quota) async {
        if (!quota.hasQuotaRemaining) {
          emit(ChartAnalysisQuotaExceeded(quota));
          return;
        }

        // CRITICAL: For intelligent analysis, ALWAYS show ad before proceeding
        // This covers OpenAI API costs for free plan users
        emit(const ChartAnalysisAdShowing());

        // Store the context from the event
        if (event.context == null) {
          emit(const ChartAnalysisError('Unable to show ad: context not available'));
          return;
        }

        // Try to show the ad
        final adShown = await adManager.showForAnalysis(
          event.context!,
          onAdClosed: () async {
            // Ad was shown and closed successfully, proceed with analysis
            if (!emit.isDone) {
              final images = event.imageUrls.map((path) => File(path)).toList();
              await _startAnalysisWithTracking(
                images,
                event.title,
                event.analysisType,
                event.notes,
                emit,
              );
            }
          },
          onAdFailed: () {
            // Ad failed to load or show, don't allow analysis
            if (!emit.isDone) {
              emit(const ChartAnalysisError(
                'Unable to load ad. Please check your internet connection and try again.',
              ));
            }
          },
        );

        // If ad couldn't be shown (returned false), emit error
        if (!adShown && !emit.isDone) {
          emit(const ChartAnalysisError(
            'Unable to load ad. Please check your internet connection and try again.',
          ));
        }
      },
    );
  }

  void showAdIfAllowed(BuildContext context, {VoidCallback? onAdClosed}) {
    adManager.showIfAllowed(context, onAdClosed: onAdClosed);
  }

  Future<void> showAdForQuotaBoost(BuildContext context) async {
    final success = await adManager.showForQuotaBoost(
      context,
      onAdWatched: () => add(const AdWatchedEvent(adWatchedSuccessfully: true)),
      onAdFailed: () => add(const AdWatchedEvent(adWatchedSuccessfully: false)),
    );

    if (!success) {
      add(const AdWatchedEvent(adWatchedSuccessfully: false));
    }
  }

  void _onImagesSelected(
    ImagesSelectedEvent event,
    Emitter<ChartAnalysisState> emit,
  ) {
    emit(ChartAnalysisImagesSelected(event.images));
  }

  void _onImageUploadStarted(
    ImageUploadStartedEvent event,
    Emitter<ChartAnalysisState> emit,
  ) {
    // Initialize upload progress for each image
    final initialProgress = event.images.map((image) {
      return UploadProgress(
        imageId: image.path,
        progress: 0.0,
        status: UploadStatus.pending,
      );
    }).toList();

    emit(ChartAnalysisUploading(0.0, initialProgress));
  }

  void _onImageUploadProgress(
    ImageUploadProgressEvent event,
    Emitter<ChartAnalysisState> emit,
  ) {
    emit(ChartAnalysisUploading(event.overallProgress, event.imageProgress));
  }

  void _onImageUploadCompleted(
    ImageUploadCompletedEvent event,
    Emitter<ChartAnalysisState> emit,
  ) {
    emit(ChartAnalysisUploadCompleted(event.uploadedImageUrls));
  }

  void _onImageUploadCancelled(
    ImageUploadCancelledEvent event,
    Emitter<ChartAnalysisState> emit,
  ) {
    emit(const ChartAnalysisUploadCancelled());
  }

  void _onImageUploadError(
    ImageUploadErrorEvent event,
    Emitter<ChartAnalysisState> emit,
  ) {
    emit(ChartAnalysisError(event.errorMessage));
  }

  // New event handlers for analysis loading states
  void _onCancelRequested(
    ChartAnalysisCancelRequested event,
    Emitter<ChartAnalysisState> emit,
  ) {
    _timeoutTimer?.cancel();
    _progressTimer?.cancel();
    emit(const ChartAnalysisCancelled(
      reason: 'User requested cancellation',
      shouldReturnToUpload: true,
    ));
  }

  void _onProgressUpdated(
    ChartAnalysisProgressUpdated event,
    Emitter<ChartAnalysisState> emit,
  ) {
    emit(ChartAnalysisAnalyzing(
      progress: event.progress,
      imageStatuses: event.imageStatuses,
      estimatedTimeRemaining: event.estimatedTimeRemaining,
      currentPhase: event.currentPhase,
    ));
  }

  void _onTimeout(
    ChartAnalysisTimeoutEvent event,
    Emitter<ChartAnalysisState> emit,
  ) {
    _timeoutTimer?.cancel();
    _progressTimer?.cancel();
    emit(ChartAnalysisTimeout(
      timeoutDuration: event.timeoutDuration,
      canRetry: true,
      timeoutMessage: event.timeoutMessage,
    ));
  }

  Future<void> _onRetry(
    ChartAnalysisRetryEvent event,
    Emitter<ChartAnalysisState> emit,
  ) async {
    emit(const ChartAnalysisLoading());

    // Simulate enhanced retry logic with exponential backoff
    final backoffDelay = Duration(seconds: 2 * event.retryAttempt);
    await Future.delayed(backoffDelay);

    // Convert image URLs (paths) to File objects
    final images = event.imageUrls.map((path) => File(path)).toList();

    final analysisResult = await uploadAndAnalyzeUseCase(UploadAndAnalyzeParams(
      images: images,
      analysisType: event.analysisType,
      title: event.title,
      notes: event.notes,
    ));

    analysisResult.fold(
      (failure) { if (!emit.isDone) emit(ChartAnalysisError(failure.firstMessage)); },
        (analysis) { if (!emit.isDone) emit(ChartAnalysisCompleted(analysis)); },
    );
  }

  // Helper method to start analysis with timeout and progress tracking
  Future<void> _startAnalysisWithTracking(
    List<File> images,
    String title,
    String analysisType,
    String? notes,
    Emitter<ChartAnalysisState> emit,
  ) async {
    // Initialize image statuses
    final imageStatuses = images.asMap().entries.map((entry) {
      return ImageProcessingStatus(
        imageId: 'image_${entry.key}',
        imageName: 'Image ${entry.key + 1}',
        phase: ProcessingPhase.pending,
        progress: 0.0,
        startTime: DateTime.now(),
      );
    }).toList();

    // Start with analyzing state
    emit(ChartAnalysisAnalyzing(
      progress: 0.0,
      imageStatuses: imageStatuses,
      estimatedTimeRemaining: Duration(seconds: images.length * 20),
      currentPhase: 'Initializing analysis...',
    ));

    // Setup timeout timer
    _timeoutTimer = Timer(_defaultTimeout, () {
      if (!emit.isDone) {
        emit(ChartAnalysisTimeout(
          timeoutDuration: _defaultTimeout,
          canRetry: true,
          timeoutMessage: 'Analysis timed out after ${_defaultTimeout.inSeconds} seconds. This may be due to server load or large image files.',
        ));
      }
    });

    // Simulate progress updates
    await _simulateProgressUpdates(imageStatuses, emit);

    // Start actual analysis
    if (!emit.isDone) {
      await _performActualAnalysis(title, images, analysisType, notes, emit);
    }
  }

  Future<void> _simulateProgressUpdates(
    List<ImageProcessingStatus> initialStatuses,
    Emitter<ChartAnalysisState> emit,
  ) async {
    int progressStep = 0;
    final totalSteps = initialStatuses.length * 3; // 3 phases per image

    while (progressStep < totalSteps && !emit.isDone) {
      await Future.delayed(const Duration(seconds: 2));

      if (emit.isDone) break;

      final imageIndex = progressStep ~/ 3;
      final phaseIndex = progressStep % 3;
      final phases = [ProcessingPhase.uploading, ProcessingPhase.analyzing, ProcessingPhase.completed];
      final phaseNames = ['Uploading', 'Analyzing', 'Completed'];

      if (imageIndex < initialStatuses.length) {
        final updatedStatuses = List<ImageProcessingStatus>.from(initialStatuses);
        updatedStatuses[imageIndex] = updatedStatuses[imageIndex].copyWith(
          phase: phases[phaseIndex],
          progress: phaseIndex == 2 ? 1.0 : (phaseIndex + 1) * 0.5,
        );

        final overallProgress = (progressStep + 1) / totalSteps;
        final remainingSteps = totalSteps - progressStep - 1;
        final estimatedRemaining = Duration(seconds: remainingSteps * 2);

        if (!emit.isDone) {
          emit(ChartAnalysisAnalyzing(
            progress: overallProgress,
            imageStatuses: updatedStatuses,
            estimatedTimeRemaining: estimatedRemaining,
            currentPhase: 'Processing Image ${imageIndex + 1}: ${phaseNames[phaseIndex]}',
          ));
        }
      }

      progressStep++;
    }
  }

  Future<void> _performActualAnalysis(
    String title,
    List<File> images,
    String analysisType,
    String? notes,
    Emitter<ChartAnalysisState> emit,
  ) async {
    try {
      // Wait for simulated progress to complete
      await Future.delayed(Duration(seconds: images.length * 6));

      _timeoutTimer?.cancel();
      _progressTimer?.cancel();

      final analysisResult = await uploadAndAnalyzeUseCase(UploadAndAnalyzeParams(
        images: images,
        analysisType: analysisType,
        title: title,
        notes: notes,
      ));

      analysisResult.fold(
        (failure) {
          if (!emit.isDone) {
            // Check if it's an authentication error
            if (failure is ServerFailure && failure.statusCode == 401) {
              emit(const ChartAnalysisError('Session expired. Please log in again to continue.'));
            } else {
              emit(ChartAnalysisError(failure.firstMessage));
            }
          }
        },
        (analysis) { if (!emit.isDone) emit(ChartAnalysisCompleted(analysis)); },
      );
    } catch (e) {
      _timeoutTimer?.cancel();
      _progressTimer?.cancel();
      emit(ChartAnalysisError('Analysis failed: ${e.toString()}'));
    }
  }
}