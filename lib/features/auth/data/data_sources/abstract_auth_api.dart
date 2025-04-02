import 'package:crypto_alert/data/models/auth_response.dart';
import 'package:crypto_alert/data/models/user.dart';
import 'package:crypto_alert/data/models/device_token_res.dart';
import 'package:crypto_alert/features/auth/domain/models/create_device_token_dto.dart';
import 'package:crypto_alert/features/auth/domain/models/token_status_dto.dart';

abstract class AbstractAuthApi {
  Future<AuthResponse> login(String email, String password);
  Future<AuthResponse> register(
      String email, String password, bool acceptedTerms);
  Future<User> getSession();
  Future<void> registerDeviceToken(CreateDeviceTokenDto deviceTokenDto);
  Future<DeviceTokenRes> getDeviceTokenStatus(TokenStatusDto tokenStatusDto);
}
