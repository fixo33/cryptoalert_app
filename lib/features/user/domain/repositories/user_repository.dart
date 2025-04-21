import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/user/domain/models/change_password_dto.dart';

abstract class UserRepository {
  Future<Either<Failure, void>> changePassword(ChangePasswordDto dto);
}
