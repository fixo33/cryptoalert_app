import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/data/models/auth_response.dart';
import 'package:crypto_alert/features/auth/domain/repositories/auth_repository.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

class RegisterUseCase extends UseCase<AuthResponse, RegisterParams> {
  final AuthRepository authRepository;

  RegisterUseCase(this.authRepository);

  @override
  Future<Either<Failure, AuthResponse>> call(RegisterParams params) async {
    return await authRepository.register(
        params.email, params.password, params.acceptedTerms);
  }
}

class RegisterParams {
  final String email;
  final String password;
  final bool acceptedTerms;

  RegisterParams(
      {required this.email,
      required this.password,
      required this.acceptedTerms});
}
