import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:dio/dio.dart';
import 'package:tradevigil/features/user/data/data_sources/abstract_user_api.dart';
import 'package:tradevigil/features/user/domain/models/change_password_dto.dart';

class UserImplApi extends AbstractUserApi {
  final DioClient _dioClient;

  UserImplApi(this._dioClient);

  @override
  Future<void> changePassword(ChangePasswordDto dto) async {
    try {
      await _dioClient.dio.patch(
        '/users/change-password',
        data: dto.toJson(),
      );
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data['message'] ?? 'Error al cambiar contraseña',
        e.response?.statusCode,
      );
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
