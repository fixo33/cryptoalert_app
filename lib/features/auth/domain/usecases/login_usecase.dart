import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/data/models/auth_response.dart';
import 'package:crypto_alert/features/auth/domain/repositories/auth_repository.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

class LoginUseCase extends UseCase<AuthResponse, LoginParams> {
  final AuthRepository authRepository;

  LoginUseCase(this.authRepository);

  @override
  Future<Either<Failure, AuthResponse>> call(LoginParams params) async {
    return await authRepository.login(params.email, params.password);
  }
}

class LoginParams {
  final String email;
  final String password;

  LoginParams({required this.email, required this.password});
}