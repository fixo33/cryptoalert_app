import 'package:crypto_alert/core/network/error/failures.dart';
import 'package:crypto_alert/data/models/auth_response.dart';
import 'package:crypto_alert/data/models/user.dart';
import 'package:dartz/dartz.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthResponse>> login(String email, String password);
  Future<Either<Failure, AuthResponse>> register(
      String email, String password, bool acceptedTerms);
  Future<Either<Failure, User>> getSession();
}
