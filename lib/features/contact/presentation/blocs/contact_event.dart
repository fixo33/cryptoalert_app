part of '../blocs/contact_bloc.dart';

abstract class ContactEvent {}

class SendContactEmailEvent extends ContactEvent {
  final String name;
  final String email;
  final String subject;
  final String message;

  SendContactEmailEvent({
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
  });
}
