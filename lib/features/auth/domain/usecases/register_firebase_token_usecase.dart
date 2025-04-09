import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/features/auth/domain/models/create_device_token_dto.dart';
import 'package:tradevigil/features/auth/domain/repositories/auth_repository.dart';
import 'package:tradevigil/core/utils/usecases/usecase.dart';
import 'package:dartz/dartz.dart';

class RegisterFirebaseTokenUseCase
    extends UseCase<void, RegisterFirebaseTokenParams> {
  final AuthRepository authRepository;

  RegisterFirebaseTokenUseCase(this.authRepository);

  @override
  Future<Either<Failure, void>> call(RegisterFirebaseTokenParams params) async {
    return await authRepository.registerDeviceToken(params.deviceTokenDto);
  }
}

class RegisterFirebaseTokenParams {
  final CreateDeviceTokenDto deviceTokenDto;

  RegisterFirebaseTokenParams({required this.deviceTokenDto});
}
