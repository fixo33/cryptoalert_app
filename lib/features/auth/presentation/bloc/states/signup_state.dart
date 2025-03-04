part of '../blocs/signup_bloc.dart';

abstract class SignupState extends Equatable {
  const SignupState();
  @override
  List<Object?> get props => [];
}

class SignupInitial extends SignupState {}

class SignupLoading extends SignupState {}

class SignupFailure extends SignupState {
  final String message;
  const SignupFailure({required this.message});
  @override
  List<Object?> get props => [message];
}

class SignupSuccess extends SignupState {
  final AuthResponse authResponse;
  const SignupSuccess({required this.authResponse});
  @override
  List<Object?> get props => [authResponse];
}
