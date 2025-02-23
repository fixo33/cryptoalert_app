import 'package:crypto_alert/data/models/auth_response.dart';
import 'package:crypto_alert/data/models/user.dart';

abstract class AbstractAuthApi {
  Future<AuthResponse> login(String email, String password);
  Future<AuthResponse> register(
      String email, String password, bool acceptedTerms);
  Future<User> getSession(); // nuevo método
}
