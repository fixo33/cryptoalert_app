import 'package:tradevigil/features/user/domain/models/change_password_dto.dart';

abstract class AbstractUserApi {
  Future<void> changePassword(ChangePasswordDto dto);
}
