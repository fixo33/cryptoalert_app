import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:tradevigil/data/models/auth_response.dart';
import 'package:tradevigil/features/auth/domain/repositories/auth_repository.dart';

class LoginWithGoogleUseCase
    extends UseCase<AuthResponse, LoginWithGoogleParams> {
  final AuthRepository authRepository;

  LoginWithGoogleUseCase(this.authRepository);

  @override
  Future<Either<Failure, AuthResponse>> call(
      LoginWithGoogleParams params) async {
    return await authRepository.loginWithGoogle(params.idToken);
  }
}

class LoginWithGoogleParams {
  final String idToken;

  LoginWithGoogleParams({required this.idToken});
}
