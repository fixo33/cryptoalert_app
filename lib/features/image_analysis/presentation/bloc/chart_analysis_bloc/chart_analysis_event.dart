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