part of 'chart_analysis_bloc.dart';

import 'dart:io';
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';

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