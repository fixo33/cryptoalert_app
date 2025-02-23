class SessionResponse {
  final String userId;
  final String username;

  SessionResponse({required this.userId, required this.username});

  factory SessionResponse.fromJson(Map<String, dynamic> json) {
    return SessionResponse(
      userId: json['userId'],
      username: json['username'],
    );
  }
}
