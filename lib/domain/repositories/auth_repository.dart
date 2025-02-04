import 'package:crypto_alert/data/models/auth_response.dart';

// Mover a domain

abstract class AuthRepository {
  Future<AuthResponse> login(String email, String password);
  Future<AuthResponse> register(
      String email, String password, bool acceptedTerms);
}
