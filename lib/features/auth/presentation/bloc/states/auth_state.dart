part of '../blocs/auth_bloc.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class Authenticated extends AuthState {
  final AuthResponse authResponse;
  const Authenticated({required this.authResponse});

  @override
  List<Object?> get props => [authResponse];
}

class Unauthenticated extends AuthState {}

class AuthLoading extends AuthState {}
