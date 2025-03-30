part of 'account_settings_bloc.dart';

sealed class AccountSettingsState extends Equatable {
  const AccountSettingsState();

  @override
  List<Object> get props => [];
}

final class AccountSettingsInitial extends AccountSettingsState {}

final class AccountSettingsLoading extends AccountSettingsState {}

final class AccountSettingsLoaded extends AccountSettingsState {
  final String email;
  final String plan; // Nuevo campo para el plan contratado

  const AccountSettingsLoaded({
    required this.email,
    required this.plan,
  });

  @override
  List<Object> get props => [email, plan];
}

final class AccountSettingsError extends AccountSettingsState {
  final String message;

  const AccountSettingsError({required this.message});

  @override
  List<Object> get props => [message];
}
