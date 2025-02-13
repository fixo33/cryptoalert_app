import 'package:crypto_alert/shared/data/data_sources/local/token_local_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenLocalDataSourceImpl implements TokenLocalDataSource {
  final SharedPreferences sharedPreferences;

  static const _tokenKey = 'TOKEN_SESSION';

  TokenLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<void> cacheToken(String token) async {
    await sharedPreferences.setString(_tokenKey, token);
  }

  @override
  Future<String?> getToken() async {
    return sharedPreferences.getString(_tokenKey);
  }

  @override
  Future<void> removeToken() async {
    await sharedPreferences.remove(_tokenKey);
  }
}
