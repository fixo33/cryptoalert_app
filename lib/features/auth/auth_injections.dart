import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/features/auth/data/data_sources/abstract_auth_api.dart';
import 'package:tradevigil/features/auth/data/data_sources/auth_impl_api.dart';
import 'package:tradevigil/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:tradevigil/features/auth/domain/repositories/auth_repository.dart';
import 'package:tradevigil/features/auth/domain/usecases/get_device_token_status_usecase.dart';
import 'package:tradevigil/features/auth/domain/usecases/login_usecase.dart';
import 'package:tradevigil/features/auth/domain/usecases/get_session_usecase.dart'; // Agregada
import 'package:tradevigil/features/auth/domain/usecases/register_firebase_token_usecase.dart';
import 'package:tradevigil/features/auth/domain/usecases/register_usecase.dart';
import 'package:tradevigil/features/auth/domain/usecases/login_with_google_usecase.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/signup_bloc.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';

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
  sl.registerSingleton<LoginWithGoogleUseCase>(
    LoginWithGoogleUseCase(sl<AuthRepository>()),
  );
  // Registro de GetSessionUseCase
  sl.registerLazySingleton<GetSessionUseCase>(
    () => GetSessionUseCase(sl<AuthRepository>()),
  );
  // Inyección del AuthBloc con sus dependencias
  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      tokenRepository:
          sl<TokenRepository>(), // Se asume que TokenRepository está registrado
      getSessionUseCase: sl<GetSessionUseCase>(),
    ),
  );
  sl.registerSingleton<RegisterUseCase>(
    RegisterUseCase(sl<AuthRepository>()),
  );

  sl.registerFactory(() => SignupBloc(registerUseCase: sl()));
  sl.registerSingleton<RegisterFirebaseTokenUseCase>(
    RegisterFirebaseTokenUseCase(sl<AuthRepository>()),
  );
  sl.registerSingleton<GetDeviceTokenStatusUseCase>(
    GetDeviceTokenStatusUseCase(sl<AuthRepository>()),
  );
}
