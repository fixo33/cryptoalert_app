import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/create_chart_analysis_usecase.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';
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
}