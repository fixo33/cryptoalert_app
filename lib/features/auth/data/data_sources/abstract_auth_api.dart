import 'package:tradevigil/data/models/auth_response.dart';
import 'package:tradevigil/data/models/user.dart';
import 'package:tradevigil/data/models/device_token_res.dart';
import 'package:tradevigil/features/auth/domain/models/create_device_token_dto.dart';
import 'package:tradevigil/features/auth/domain/models/token_status_dto.dart';

abstract class AbstractAuthApi {
  Future<AuthResponse> login(String email, String password);
  Future<AuthResponse> register(
      String email, String password, bool acceptedTerms);
  Future<AuthResponse> loginWithGoogle(String idToken);
  Future<User> getSession();
  Future<void> registerDeviceToken(CreateDeviceTokenDto deviceTokenDto);
  Future<DeviceTokenRes> getDeviceTokenStatus(TokenStatusDto tokenStatusDto);
}
