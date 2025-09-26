import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/domain/usecases/get_analysis_quota_usecase.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';

part 'quota_event.dart';
part 'quota_state.dart';

class QuotaBloc extends Bloc<QuotaEvent, QuotaState> {
  final GetAnalysisQuotaUseCase getQuotaUseCase;

  QuotaBloc({
    required this.getQuotaUseCase,
  }) : super(const QuotaInitial()) {

    on<LoadQuotaEvent>(_onLoadQuota);
    on<RefreshQuotaEvent>(_onRefreshQuota);
  }

  Future<void> _onLoadQuota(
    LoadQuotaEvent event,
    Emitter<QuotaState> emit,
  ) async {
    emit(const QuotaLoading());

    final result = await getQuotaUseCase(NoParams());
    result.fold(
      (failure) => emit(QuotaError(failure.firstMessage)),
      (quota) => emit(QuotaLoaded(quota)),
    );
  }

  Future<void> _onRefreshQuota(
    RefreshQuotaEvent event,
    Emitter<QuotaState> emit,
  ) async {
    // Keep current state visible while refreshing
    add(const LoadQuotaEvent());
  }
}