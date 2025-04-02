class TokenStatusDto {
  final String deviceId;

  TokenStatusDto({
    required this.deviceId,
  });

  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId,
    };
  }
}
