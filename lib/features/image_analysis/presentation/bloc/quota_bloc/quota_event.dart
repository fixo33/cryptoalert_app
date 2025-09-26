part of 'quota_bloc.dart';

abstract class QuotaEvent extends Equatable {
  const QuotaEvent();

  @override
  List<Object> get props => [];
}

class LoadQuotaEvent extends QuotaEvent {
  const LoadQuotaEvent();
}

class RefreshQuotaEvent extends QuotaEvent {
  const RefreshQuotaEvent();
}