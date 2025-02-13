
import 'package:crypto_alert/shared/data/data_sources/local/token_local_data_source.dart';
import 'package:crypto_alert/shared/domain/repositories/token_repository.dart';

class TokenRepositoryImpl implements TokenRepository {
  final TokenLocalDataSource tokenLocalDataSource;

  TokenRepositoryImpl(this.tokenLocalDataSource);

  @override
  Future<void> saveToken(String token) async {
    await tokenLocalDataSource.cacheToken(token);
  }

  @override
  Future<String?> fetchToken() async {
    return tokenLocalDataSource.getToken();
  }

  @override
  Future<void> clearToken() async {
    await tokenLocalDataSource.removeToken();
  }
}