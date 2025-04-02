import 'package:dartz/dartz.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/data/models/device_token_res.dart';
import 'package:crypto_alert/features/auth/domain/repositories/auth_repository.dart';
import 'package:crypto_alert/features/auth/domain/models/token_status_dto.dart';

class GetDeviceTokenStatusUseCase {
  final AuthRepository repository;

  GetDeviceTokenStatusUseCase(this.repository);

  Future<Either<Failure, DeviceTokenRes>> call(
      TokenStatusDto tokenStatusDto) async {
    return await repository.getDeviceTokenStatus(tokenStatusDto);
  }
}
