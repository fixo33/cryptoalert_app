import 'package:equatable/equatable.dart';
import 'package:crypto_alert/data/models/device_token_res.dart';

abstract class PushNotificationState extends Equatable {
  const PushNotificationState();

  @override
  List<Object?> get props => [];
}

class PushNotificationInitial extends PushNotificationState {}

class PushNotificationLoading extends PushNotificationState {}

class PushPermissionChecked extends PushNotificationState {
  final bool hasPermission;

  const PushPermissionChecked({required this.hasPermission});

  @override
  List<Object?> get props => [hasPermission];
}

class TokenStatusChecked extends PushNotificationState {
  final DeviceTokenRes tokenStatus;
  final bool hasPermission;
  final String tokenFirebase;

  const TokenStatusChecked({
    required this.tokenStatus,
    required this.hasPermission,
    required this.tokenFirebase,
  });

  bool get isFullyRegistered =>
      tokenStatus.registered && tokenFirebase == tokenStatus.token;

  bool get isFullyConfigured => hasPermission && isFullyRegistered;

  @override
  List<Object?> get props => [tokenStatus, hasPermission, tokenFirebase];
}

class TokenRegistered extends PushNotificationState {
  final bool success;

  const TokenRegistered({required this.success});

  @override
  List<Object?> get props => [success];
}

class TestNotificationSent extends PushNotificationState {}

class PushNotificationError extends PushNotificationState {
  final String message;

  const PushNotificationError({required this.message});

  @override
  List<Object?> get props => [message];
}
