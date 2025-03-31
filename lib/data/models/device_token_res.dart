class DeviceTokenRes {
  final bool registered;
  final String token;
  final String platform;
  final String deviceId;
  final bool isActive;

  DeviceTokenRes({
    required this.registered,
    required this.token,
    required this.platform,
    required this.deviceId,
    required this.isActive,
  });

  factory DeviceTokenRes.fromJson(Map<String, dynamic> json) {
    return DeviceTokenRes(
      registered: json['registered'] as bool,
      token: json['token'] as String,
      platform: json['platform'] as String,
      deviceId: json['deviceId'] as String,
      isActive: json['isActive'] as bool,
    );
  }
}
