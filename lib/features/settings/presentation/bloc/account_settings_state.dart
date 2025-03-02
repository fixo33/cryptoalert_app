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

  const AccountSettingsLoaded({required this.email});

  @override
  List<Object> get props => [email];
}

final class AccountSettingsError extends AccountSettingsState {
  final String message;

  const AccountSettingsError({required this.message});

  @override
  List<Object> get props => [message];
}
