// auth_repository_impl.dart
import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/data/models/auth_response.dart';
import 'package:crypto_alert/domain/repositories/auth_repository.dart';
import 'package:dio/dio.dart';

class AuthRepositoryImpl implements AuthRepository {
  final DioClient _dioClient;

  AuthRepositoryImpl(this._dioClient);

  @override
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await _dioClient.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message']);
    }
  }

  @override
  Future<AuthResponse> register(
      String email, String password, bool acceptedTerms) async {
    try {
      final response = await _dioClient.dio.post(
        '/auth/register',
        data: {
          'email': email,
          'password': password,
          'acceptedTerms': acceptedTerms,
        },
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message']);
    }
  }
}
