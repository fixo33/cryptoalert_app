import 'package:dartz/dartz.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/data/models/device_token_res.dart';
import 'package:tradevigil/features/auth/domain/repositories/auth_repository.dart';
import 'package:tradevigil/features/auth/domain/models/token_status_dto.dart';

class GetDeviceTokenStatusUseCase {
  final AuthRepository repository;

  GetDeviceTokenStatusUseCase(this.repository);

  Future<Either<Failure, DeviceTokenRes>> call(
      TokenStatusDto tokenStatusDto) async {
    return await repository.getDeviceTokenStatus(tokenStatusDto);
  }
}
