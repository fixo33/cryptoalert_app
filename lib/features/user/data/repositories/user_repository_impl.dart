import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:dartz/dartz.dart';
import 'package:tradevigil/features/user/data/data_sources/abstract_user_api.dart';
import 'package:tradevigil/features/user/domain/models/change_password_dto.dart';
import 'package:tradevigil/features/user/domain/repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final AbstractUserApi _userApi;

  UserRepositoryImpl(this._userApi);

  @override
  Future<Either<Failure, void>> changePassword(ChangePasswordDto dto) async {
    try {
      await _userApi.changePassword(dto);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }
}
