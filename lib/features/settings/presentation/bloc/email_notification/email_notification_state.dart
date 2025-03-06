import 'package:crypto_alert/data/models/user.dart';
import 'package:equatable/equatable.dart';

abstract class EmailNotificationState extends Equatable {
  const EmailNotificationState();

  @override
  List<Object?> get props => [];
}

class EmailNotificationInitial extends EmailNotificationState {}

class EmailNotificationLoading extends EmailNotificationState {}

class UserSessionLoaded extends EmailNotificationState {
  final User user;

  const UserSessionLoaded({required this.user});

  @override
  List<Object?> get props => [user];
}

class EmailNotificationSendSuccess extends EmailNotificationState {}

class EmailNotificationError extends EmailNotificationState {
  final String message;

  const EmailNotificationError({required this.message});

  @override
  List<Object?> get props => [message];
}
