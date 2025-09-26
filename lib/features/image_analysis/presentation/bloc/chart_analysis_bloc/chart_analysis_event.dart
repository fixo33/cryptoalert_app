part of 'chart_analysis_bloc.dart';

import 'dart:io';
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';

abstract class ChartAnalysisEvent extends Equatable {
  const ChartAnalysisEvent();

  @override
  List<Object?> get props => [];
}

class StartAnalysisEvent extends ChartAnalysisEvent {
  final String title;
  final List<String> imageUrls;
  final String analysisType;
  final String? notes;

  const StartAnalysisEvent({
    required this.title,
    required this.imageUrls,
    required this.analysisType,
    this.notes,
  });

  @override
  List<Object?> get props => [title, imageUrls, analysisType, notes];
}

class CheckQuotaEvent extends ChartAnalysisEvent {
  const CheckQuotaEvent();
}

class ShowInterstitialAdEvent extends ChartAnalysisEvent {
  const ShowInterstitialAdEvent();
}

class ImagesSelectedEvent extends ChartAnalysisEvent {
  final List<File> images;

  const ImagesSelectedEvent(this.images);

  @override
  List<Object> get props => [images];
}

class ImageUploadStartedEvent extends ChartAnalysisEvent {
  final List<File> images;

  const ImageUploadStartedEvent(this.images);

  @override
  List<Object> get props => [images];
}

class ImageUploadProgressEvent extends ChartAnalysisEvent {
  final double overallProgress;
  final List<UploadProgress> imageProgress;

  const ImageUploadProgressEvent(this.overallProgress, this.imageProgress);

  @override
  List<Object> get props => [overallProgress, imageProgress];
}

class ImageUploadCompletedEvent extends ChartAnalysisEvent {
  final List<String> uploadedImageUrls;

  const ImageUploadCompletedEvent(this.uploadedImageUrls);

  @override
  List<Object> get props => [uploadedImageUrls];
}

class ImageUploadCancelledEvent extends ChartAnalysisEvent {
  const ImageUploadCancelledEvent();
}

class ImageUploadErrorEvent extends ChartAnalysisEvent {
  final String errorMessage;

  const ImageUploadErrorEvent(this.errorMessage);

  @override
  List<Object> get props => [errorMessage];
}