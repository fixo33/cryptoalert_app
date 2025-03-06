import 'package:equatable/equatable.dart';

abstract class EmailNotificationEvent extends Equatable {
  const EmailNotificationEvent();

  @override
  List<Object> get props => [];
}

class GetUserSessionEvent extends EmailNotificationEvent {}

class SendTestEmailEvent extends EmailNotificationEvent {
  final String email;

  const SendTestEmailEvent({required this.email});

  @override
  List<Object> get props => [email];
}
