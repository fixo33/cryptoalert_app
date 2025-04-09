import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/shared/data/data_sources/local/token_local_data_source.dart';
import 'package:tradevigil/shared/data/data_sources/local/token_local_data_source_impl.dart';
import 'package:tradevigil/shared/data/repositories/token_repository_impl.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

initAppInjections() async {
  // sl.registerFactory<AppSharedPrefs>(() => AppSharedPrefs(sl()));

  // Registra el data source
  sl.registerSingleton<TokenLocalDataSource>(
      TokenLocalDataSourceImpl(sl<SharedPreferences>()));

  // Registra el repositorio
  sl.registerSingleton<TokenRepository>(
      TokenRepositoryImpl(sl<TokenLocalDataSource>()));
}
