part of '../blocs/auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthLoggedIn extends AuthEvent {
  final AuthResponse authResponse;
  const AuthLoggedIn({required this.authResponse});

  @override
  List<Object?> get props => [authResponse];
}

class AuthLoggedOut extends AuthEvent {}

class AuthCheckRequested extends AuthEvent {}
