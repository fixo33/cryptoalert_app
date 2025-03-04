part of '../blocs/signup_bloc.dart';

abstract class SignupEvent extends Equatable {
  const SignupEvent();
  @override
  List<Object> get props => [];
}

class SignupSubmitted extends SignupEvent {
  final String email;
  final String password;
  final bool acceptedTerms;

  const SignupSubmitted(
      {required this.email,
      required this.password,
      required this.acceptedTerms});

  @override
  List<Object> get props => [email, password, acceptedTerms];
}
