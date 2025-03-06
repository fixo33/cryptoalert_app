class CreateDeviceTokenDto {
  final String userId;
  final String token;
  final String platform;
  final DateTime createdAt;
  final String deviceId;

  CreateDeviceTokenDto({
    required this.userId,
    required this.token,
    required this.platform,
    required this.createdAt,
    required this.deviceId,
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'token': token,
      'platform': platform,
      'createdAt': createdAt.toIso8601String(),
      'deviceId': deviceId,
    };
  }
}
