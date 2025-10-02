part of 'chart_analysis_bloc.dart';

abstract class ChartAnalysisState extends Equatable {
  const ChartAnalysisState();

  @override
  List<Object?> get props => [];
}

class ChartAnalysisInitial extends ChartAnalysisState {
  const ChartAnalysisInitial();
}

class ChartAnalysisLoading extends ChartAnalysisState {
  const ChartAnalysisLoading();
}

class ChartAnalysisCompleted extends ChartAnalysisState {
  final ChartAnalysis analysis;

  const ChartAnalysisCompleted(this.analysis);

  @override
  List<Object> get props => [analysis];
}

class ChartAnalysisError extends ChartAnalysisState {
  final String message;

  const ChartAnalysisError(this.message);

  @override
  List<Object> get props => [message];
}

class ChartAnalysisQuotaExceeded extends ChartAnalysisState {
  final AnalysisQuota quota;

  const ChartAnalysisQuotaExceeded(this.quota);

  @override
  List<Object> get props => [quota];
}

class ChartAnalysisAdShowing extends ChartAnalysisState {
  const ChartAnalysisAdShowing();
}

class ChartAnalysisAdWatched extends ChartAnalysisState {
  final bool adWatchedSuccessfully;
  final AnalysisQuota updatedQuota;

  const ChartAnalysisAdWatched({
    required this.adWatchedSuccessfully,
    required this.updatedQuota,
  });

  @override
  List<Object> get props => [adWatchedSuccessfully, updatedQuota];
}

class ChartAnalysisQuotaChecked extends ChartAnalysisState {
  final AnalysisQuota quota;

  const ChartAnalysisQuotaChecked(this.quota);

  @override
  List<Object> get props => [quota];
}

class ChartAnalysisImagesSelected extends ChartAnalysisState {
  final List<File> images;

  const ChartAnalysisImagesSelected(this.images);

  @override
  List<Object> get props => [images];
}

class ChartAnalysisUploading extends ChartAnalysisState {
  final double overallProgress;
  final List<UploadProgress> imageProgress;

  const ChartAnalysisUploading(this.overallProgress, this.imageProgress);

  @override
  List<Object> get props => [overallProgress, imageProgress];
}

class ChartAnalysisUploadCompleted extends ChartAnalysisState {
  final List<String> uploadedImageUrls;

  const ChartAnalysisUploadCompleted(this.uploadedImageUrls);

  @override
  List<Object> get props => [uploadedImageUrls];
}

class ChartAnalysisUploadCancelled extends ChartAnalysisState {
  const ChartAnalysisUploadCancelled();
}

// New states for analysis loading and progress tracking
class ChartAnalysisAnalyzing extends ChartAnalysisState {
  final double progress; // 0.0 to 1.0 overall progress
  final List<ImageProcessingStatus> imageStatuses;
  final Duration? estimatedTimeRemaining;
  final bool isCancellable;
  final String? currentPhase;

  const ChartAnalysisAnalyzing({
    required this.progress,
    required this.imageStatuses,
    this.estimatedTimeRemaining,
    this.isCancellable = true,
    this.currentPhase,
  });

  @override
  List<Object?> get props => [progress, imageStatuses, estimatedTimeRemaining, isCancellable, currentPhase];
}

class ChartAnalysisProgress extends ChartAnalysisState {
  final String currentImageId;
  final int currentImageIndex;
  final int totalImages;
  final String processingPhase; // "uploading", "analyzing", "parsing"
  final double overallProgress;

  const ChartAnalysisProgress({
    required this.currentImageId,
    required this.currentImageIndex,
    required this.totalImages,
    required this.processingPhase,
    required this.overallProgress,
  });

  @override
  List<Object> get props => [currentImageId, currentImageIndex, totalImages, processingPhase, overallProgress];
}

// REMOVED: Cancel is not supported - once analysis starts, it runs to completion
// Backend cannot abort an analysis once the HTTP request is sent
// class ChartAnalysisCancelled extends ChartAnalysisState {
//   final String reason;
//   final bool shouldReturnToUpload;
//
//   const ChartAnalysisCancelled({
//     required this.reason,
//     this.shouldReturnToUpload = true,
//   });
//
//   @override
//   List<Object> get props => [reason, shouldReturnToUpload];
// }

class ChartAnalysisTimeout extends ChartAnalysisState {
  final Duration timeoutDuration;
  final bool canRetry;
  final String timeoutMessage;

  const ChartAnalysisTimeout({
    required this.timeoutDuration,
    required this.canRetry,
    required this.timeoutMessage,
  });

  @override
  List<Object> get props => [timeoutDuration, canRetry, timeoutMessage];
}