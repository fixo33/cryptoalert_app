import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/create_chart_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';

part 'chart_analysis_event.dart';
part 'chart_analysis_state.dart';

class ChartAnalysisBloc extends Bloc<ChartAnalysisEvent, ChartAnalysisState> {
  final CreateChartAnalysisUseCase createAnalysisUseCase;
  final GetAnalysisQuotaUseCase getQuotaUseCase;
  final AdInterstitialManager adManager;

  ChartAnalysisBloc({
    required this.createAnalysisUseCase,
    required this.getQuotaUseCase,
    required this.adManager,
  }) : super(const ChartAnalysisInitial()) {

    on<CheckQuotaEvent>(_onCheckQuota);
    on<ShowInterstitialAdEvent>(_onShowInterstitialAd);
    on<StartAnalysisEvent>(_onStartAnalysis);
    on<ImagesSelectedEvent>(_onImagesSelected);
    on<ImageUploadStartedEvent>(_onImageUploadStarted);
    on<ImageUploadProgressEvent>(_onImageUploadProgress);
    on<ImageUploadCompletedEvent>(_onImageUploadCompleted);
    on<ImageUploadCancelledEvent>(_onImageUploadCancelled);
    on<ImageUploadErrorEvent>(_onImageUploadError);
  }

  Future<void> _onCheckQuota(
    CheckQuotaEvent event,
    Emitter<ChartAnalysisState> emit,
  ) async {
    emit(const ChartAnalysisLoading());

    final result = await getQuotaUseCase(NoParams());
    result.fold(
      (failure) => emit(ChartAnalysisError(failure.firstMessage)),
      (quota) {
        if (!quota.hasQuotaRemaining) {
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

  Future<void> _onStartAnalysis(
    StartAnalysisEvent event,
    Emitter<ChartAnalysisState> emit,
  ) async {
    emit(const ChartAnalysisLoading());

    // First check quota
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

        // If quota is available, proceed with analysis
        final analysisResult = await createAnalysisUseCase(CreateAnalysisParams(
          title: event.title,
          imageUrls: event.imageUrls,
          analysisType: event.analysisType,
          notes: event.notes,
        ));

        analysisResult.fold(
          (failure) => emit(ChartAnalysisError(failure.firstMessage)),
          (analysis) => emit(ChartAnalysisCompleted(analysis)),
        );
      },
    );
  }

  void showAdIfAllowed(BuildContext context, {VoidCallback? onAdClosed}) {
    adManager.showIfAllowed(context, onAdClosed: onAdClosed);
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
}