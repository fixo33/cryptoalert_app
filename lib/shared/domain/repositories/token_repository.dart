abstract class TokenRepository {
  Future<void> saveToken(String token);
  Future<String?> fetchToken();
  Future<void> clearToken();
}
