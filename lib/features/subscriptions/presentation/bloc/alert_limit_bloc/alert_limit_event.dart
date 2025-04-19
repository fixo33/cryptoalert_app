import 'package:equatable/equatable.dart';

abstract class AlertLimitEvent extends Equatable {
  const AlertLimitEvent();
  @override
  List<Object?> get props => [];
}

class CheckAlertLimitEvent extends AlertLimitEvent {}
