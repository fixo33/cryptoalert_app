import 'package:equatable/equatable.dart';

abstract class PushNotificationEvent extends Equatable {
  const PushNotificationEvent();

  @override
  List<Object> get props => [];
}

class CheckPushPermissionEvent extends PushNotificationEvent {}

class CheckTokenStatusEvent extends PushNotificationEvent {}

class RegisterDeviceTokenEvent extends PushNotificationEvent {
  final String token;
  final String platform;
  final String deviceId;

  const RegisterDeviceTokenEvent({
    required this.token,
    required this.platform,
    required this.deviceId,
  });

  @override
  List<Object> get props => [token, platform, deviceId];
}

class SendTestPushNotificationEvent extends PushNotificationEvent {}

class ToggleNotificationsEvent extends PushNotificationEvent {
  final bool enable;

  const ToggleNotificationsEvent({required this.enable});

  @override
  List<Object> get props => [enable];
}
