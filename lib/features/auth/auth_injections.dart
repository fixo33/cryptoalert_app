import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/features/auth/data/data_sources/abstract_auth_api.dart';
import 'package:crypto_alert/features/auth/data/data_sources/auth_impl_api.dart';
import 'package:crypto_alert/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:crypto_alert/features/auth/domain/repositories/auth_repository.dart';
import 'package:crypto_alert/features/auth/domain/usecases/login_usecase.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/auth_bloc.dart';

initAuthInjections() {
  sl.registerSingleton<AbstractAuthApi>(
    AuthImplApi(sl<DioClient>()),
  );
  sl.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(sl<AbstractAuthApi>()),
  );
  sl.registerSingleton<LoginUseCase>(
    LoginUseCase(sl<AuthRepository>()),
  );
  // final authBloc = AuthBloc(); // Crea la instancia de AuthBloc
  // sl.registerSingleton<AuthBloc>(authBloc);

  // sl.registerFactory<AuthBloc>(() => AuthBloc());

  // Blocs
  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(),
  );
}
