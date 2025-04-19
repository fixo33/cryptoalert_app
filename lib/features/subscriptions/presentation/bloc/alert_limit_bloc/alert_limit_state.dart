import 'package:equatable/equatable.dart';
import 'package:tradevigil/features/subscriptions/domain/model/alert_limit_status_dto.dart';

abstract class AlertLimitState extends Equatable {
  const AlertLimitState();
  @override
  List<Object?> get props => [];
}

class AlertLimitInitial extends AlertLimitState {}

class AlertLimitLoading extends AlertLimitState {}

class AlertLimitOk extends AlertLimitState {
  final AlertLimitStatusDto status;
  const AlertLimitOk(this.status);
  @override
  List<Object?> get props => [status];
}

class AlertLimitReached extends AlertLimitState {
  final AlertLimitStatusDto status;
  const AlertLimitReached(this.status);
  @override
  List<Object?> get props => [status];
}

class AlertLimitError extends AlertLimitState {
  final String message;
  const AlertLimitError(this.message);
  @override
  List<Object?> get props => [message];
}
