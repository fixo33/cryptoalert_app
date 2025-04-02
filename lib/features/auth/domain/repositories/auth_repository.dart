import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/data/models/auth_response.dart';
import 'package:crypto_alert/data/models/user.dart';
import 'package:crypto_alert/data/models/device_token_res.dart';
import 'package:dartz/dartz.dart';
import 'package:crypto_alert/features/auth/domain/models/create_device_token_dto.dart';
import 'package:crypto_alert/features/auth/domain/models/token_status_dto.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthResponse>> login(String email, String password);
  Future<Either<Failure, AuthResponse>> register(
      String email, String password, bool acceptedTerms);
  Future<Either<Failure, User>> getSession();
  Future<Either<Failure, void>> registerDeviceToken(
      CreateDeviceTokenDto deviceTokenDto);

  Future<Either<Failure, DeviceTokenRes>> getDeviceTokenStatus(
      TokenStatusDto tokenStatusDto);
}
