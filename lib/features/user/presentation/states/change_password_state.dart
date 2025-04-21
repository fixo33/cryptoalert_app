part of '../bloc/change_password_bloc.dart';

abstract class ChangePasswordState extends Equatable {
  const ChangePasswordState();
  @override
  List<Object?> get props => [];
}

class ChangePasswordInitial extends ChangePasswordState {}

class ChangePasswordLoading extends ChangePasswordState {}

class ChangePasswordFailure extends ChangePasswordState {
  final String message;
  const ChangePasswordFailure({required this.message});
  @override
  List<Object?> get props => [message];
}

class ChangePasswordSuccess extends ChangePasswordState {}
