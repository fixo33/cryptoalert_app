import 'package:dartz/dartz.dart';
import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/data/models/device_token_res.dart';
import 'package:crypto_alert/features/auth/domain/repositories/auth_repository.dart';

// ...existing code if any...

class GetDeviceTokenStatusUseCase {
  final AuthRepository repository;

  GetDeviceTokenStatusUseCase(this.repository);

  Future<Either<Failure, DeviceTokenRes>> call() async {
    return await repository.getDeviceTokenStatus();
  }
}
