import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/core/network/error/exceptions.dart';
import 'package:crypto_alert/data/models/auth_response.dart';
import 'package:crypto_alert/data/models/user.dart';
import 'package:crypto_alert/features/auth/data/data_sources/abstract_auth_api.dart';
import 'package:dio/dio.dart';

class AuthImplApi extends AbstractAuthApi {
  final DioClient _dioClient;

  AuthImplApi(this._dioClient);

  @override
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await _dioClient.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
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
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<User> getSession() async {
    try {
      final response = await _dioClient.dio.get('/auth/session');
      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'], e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
