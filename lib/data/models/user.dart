// domain/entities/user.dart
class User {
  final String? id;
  final String? email;
  final DateTime? createdAt;
  final bool? acceptedTerms;

  const User({
    this.id,
    this.email,
    this.createdAt,
    this.acceptedTerms,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] as String,
      email: json['email'] as String,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      acceptedTerms:
          json['acceptedTerms'] != null ? json['acceptedTerms'] as bool : null,
    );
  }
}
