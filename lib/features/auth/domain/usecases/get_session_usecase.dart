import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/data/models/user.dart';
import 'package:crypto_alert/features/auth/domain/repositories/auth_repository.dart';
import 'package:crypto_alert/core/utils/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

class GetSessionUseCase extends UseCase<User, NoParams> {
  final AuthRepository authRepository;

  GetSessionUseCase(this.authRepository);

  @override
  Future<Either<Failure, User>> call(NoParams params) async {
    return await authRepository.getSession();
  }
}

class NoParams {}
