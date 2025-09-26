part of 'quota_bloc.dart';

abstract class QuotaState extends Equatable {
  const QuotaState();

  @override
  List<Object> get props => [];
}

class QuotaInitial extends QuotaState {
  const QuotaInitial();
}

class QuotaLoading extends QuotaState {
  const QuotaLoading();
}

class QuotaLoaded extends QuotaState {
  final AnalysisQuota quota;

  const QuotaLoaded(this.quota);

  @override
  List<Object> get props => [quota];
}

class QuotaError extends QuotaState {
  final String message;

  const QuotaError(this.message);

  @override
  List<Object> get props => [message];
}