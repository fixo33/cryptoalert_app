part of '../bloc/change_password_bloc.dart';

abstract class ChangePasswordEvent extends Equatable {
  const ChangePasswordEvent();
  @override
  List<Object> get props => [];
}

class ChangePasswordSubmitted extends ChangePasswordEvent {
  final String newPassword;
  const ChangePasswordSubmitted({required this.newPassword});

  @override
  List<Object> get props => [newPassword];
}
