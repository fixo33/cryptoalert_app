part of 'chart_analysis_bloc.dart';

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
  final BuildContext? context; // Required for showing ads

  const StartAnalysisEvent({
    required this.title,
    required this.imageUrls,
    required this.analysisType,
    this.notes,
    this.context,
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

class AdWatchedEvent extends ChartAnalysisEvent {
  final bool adWatchedSuccessfully;

  const AdWatchedEvent({this.adWatchedSuccessfully = true});

  @override
  List<Object> get props => [adWatchedSuccessfully];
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

// New events for analysis loading states
// REMOVED: Cancel is not supported - once analysis starts, it runs to completion
// Backend cannot abort an analysis once the HTTP request is sent
// class ChartAnalysisCancelRequested extends ChartAnalysisEvent {
//   const ChartAnalysisCancelRequested();
// }

class ChartAnalysisProgressUpdated extends ChartAnalysisEvent {
  final double progress;
  final List<ImageProcessingStatus> imageStatuses;
  final Duration? estimatedTimeRemaining;
  final String? currentPhase;

  const ChartAnalysisProgressUpdated({
    required this.progress,
    required this.imageStatuses,
    this.estimatedTimeRemaining,
    this.currentPhase,
  });

  @override
  List<Object?> get props => [progress, imageStatuses, estimatedTimeRemaining, currentPhase];
}

class ChartAnalysisTimeoutEvent extends ChartAnalysisEvent {
  final Duration timeoutDuration;
  final String timeoutMessage;

  const ChartAnalysisTimeoutEvent({
    required this.timeoutDuration,
    required this.timeoutMessage,
  });

  @override
  List<Object> get props => [timeoutDuration, timeoutMessage];
}

class ChartAnalysisRetryEvent extends ChartAnalysisEvent {
  final String title;
  final List<String> imageUrls;
  final String analysisType;
  final String? notes;
  final int retryAttempt;

  const ChartAnalysisRetryEvent({
    required this.title,
    required this.imageUrls,
    required this.analysisType,
    this.notes,
    this.retryAttempt = 1,
  });

  @override
  List<Object?> get props => [title, imageUrls, analysisType, notes, retryAttempt];
}