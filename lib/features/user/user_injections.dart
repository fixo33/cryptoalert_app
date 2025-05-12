import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/features/user/data/data_sources/abstract_user_api.dart';
import 'package:tradevigil/features/user/data/data_sources/user_impl_api.dart';
import 'package:tradevigil/features/user/data/repositories/user_repository_impl.dart';
import 'package:tradevigil/features/user/domain/repositories/user_repository.dart';
import 'package:tradevigil/features/user/domain/usecases/change_password_usecase.dart';

void initUserInjections() {
  sl.registerLazySingleton<AbstractUserApi>(() => UserImplApi(sl<DioClient>()));
  sl.registerLazySingleton<UserRepository>(
      () => UserRepositoryImpl(sl<AbstractUserApi>()));

  // Registrar ChangePasswordUseCase
  sl.registerLazySingleton(() => ChangePasswordUseCase(sl<UserRepository>()));
}
