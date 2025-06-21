import 'package:tradevigil/core/network/dio_client.dart';
import 'package:tradevigil/core/network/error/exceptions.dart';
import 'package:tradevigil/data/models/auth_response.dart';
import 'package:tradevigil/data/models/user.dart';
import 'package:tradevigil/data/models/device_token_res.dart';
import 'package:tradevigil/features/auth/data/data_sources/abstract_auth_api.dart';
import 'package:tradevigil/features/auth/domain/models/create_device_token_dto.dart';
import 'package:tradevigil/features/auth/domain/models/token_status_dto.dart';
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
          'accepted_terms': acceptedTerms,
        },
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(e.response?.data['message'] ?? 'Error de servidor',
          e.response?.statusCode,
          error: e.response?.data['error']);
    }
  }

  @override
  Future<AuthResponse> loginWithGoogle(String idToken) async {
    try {
      final response = await _dioClient.dio.post(
        '/auth/google',
        data: {'idToken': idToken},
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
        e.response?.data['message'] ?? 'Error de servidor',
        e.response?.statusCode,
        error: e.response?.data['error'],
      );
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

  @override
  Future<void> registerDeviceToken(CreateDeviceTokenDto deviceTokenDto) async {
    try {
      await _dioClient.dio.post(
        '/device-token/register',
        data: deviceTokenDto.toJson(),
      );
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'] ?? 'Error al registrar token',
          e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }

  @override
  Future<DeviceTokenRes> getDeviceTokenStatus(
      TokenStatusDto tokenStatusDto) async {
    try {
      final response = await _dioClient.dio.get(
        '/device-token/status',
        data: tokenStatusDto.toJson(),
      );
      return DeviceTokenRes.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'] ?? 'Error al obtener estado del token',
          e.response?.statusCode);
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
