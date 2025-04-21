import 'package:tradevigil/core/network/error/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/features/user/domain/models/change_password_dto.dart';
import 'package:tradevigil/features/user/domain/repositories/user_repository.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';

class ChangePasswordUseCase extends UseCase<void, ChangePasswordDto> {
  final UserRepository userRepository;

  ChangePasswordUseCase(this.userRepository);

  @override
  Future<Either<Failure, void>> call(ChangePasswordDto params) async {
    return await userRepository.changePassword(params);
  }
}
