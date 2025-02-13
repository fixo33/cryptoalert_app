import 'package:crypto_alert/data/models/auth_response.dart';

abstract class AbstractAuthApi {
  Future<AuthResponse> login(String email, String password);
  Future<AuthResponse> register(
      String email, String password, bool acceptedTerms);
}