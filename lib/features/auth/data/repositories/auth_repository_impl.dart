import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/core/network/error/failures.dart';
import 'package:tradevigil/data/models/auth_response.dart';
import 'package:tradevigil/data/models/user.dart';
import 'package:tradevigil/data/models/device_token_res.dart';
import 'package:tradevigil/features/auth/data/data_sources/abstract_auth_api.dart';
import 'package:tradevigil/features/auth/domain/models/token_status_dto.dart';
import 'package:tradevigil/features/auth/domain/repositories/auth_repository.dart';
import 'package:tradevigil/features/auth/domain/models/create_device_token_dto.dart';
import 'package:dartz/dartz.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AbstractAuthApi _authApi;

  AuthRepositoryImpl(this._authApi);

  @override
  Future<Either<Failure, AuthResponse>> login(
      String email, String password) async {
    try {
      final result = await _authApi.login(email, password);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, AuthResponse>> loginWithGoogle(String idToken) async {
    try {
      final result = await _authApi.loginWithGoogle(idToken);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, AuthResponse>> register(
      String email, String password, bool acceptedTerms) async {
    try {
      final result = await _authApi.register(email, password, acceptedTerms);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } on CancelTokenException catch (e) {
      return Left(CancelTokenFailure(e.message, e.statusCode));
    }
  }

  @override
  Future<Either<Failure, User>> getSession() async {
    try {
      final result = await _authApi.getSession();
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }

  @override
  Future<Either<Failure, void>> registerDeviceToken(
      CreateDeviceTokenDto deviceTokenDto) async {
    try {
      await _authApi.registerDeviceToken(deviceTokenDto);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }

  @override
  Future<Either<Failure, DeviceTokenRes>> getDeviceTokenStatus(
      TokenStatusDto tokenStatusDto) async {
    try {
      final result = await _authApi.getDeviceTokenStatus(tokenStatusDto);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message, e.statusCode));
    } catch (e) {
      return Left(ServerFailure(e.toString(), null));
    }
  }
}
