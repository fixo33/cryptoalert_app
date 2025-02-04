// domain/entities/user.dart
class User {
  final String id;
  final String email;
  final DateTime createdAt;
  final bool acceptedTerms;

  const User({
    required this.id,
    required this.email,
    required this.createdAt,
    required this.acceptedTerms,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      acceptedTerms: json['acceptedTerms'] as bool,
    );
  }
}
