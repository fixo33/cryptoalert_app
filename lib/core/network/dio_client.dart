// dio_client.dart
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/environments/environment.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';
import 'package:dio/dio.dart';

class DioClient {
  final Dio _dio = Dio();
  final TokenRepository _tokenRepository;

  static void initDio() {}

  DioClient(this._tokenRepository) {
    _dio.options.baseUrl = Environment.baseUrl;

    // Add logging interceptor (only in debug mode)
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      requestHeader: true,
      responseHeader: true,
      error: true,
    ));

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenRepository.fetchToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          // Debug: Print headers
          print('[DioClient] Request headers: ${options.headers}');
          print('[DioClient] Token present: ${token != null}');
          handler.next(options);
        },
        onError: (DioException error, handler) async {
          print('[DioClient] Error: ${error.response?.statusCode} - ${error.response?.data}');
          if (error.response?.statusCode == 401) {
            // Limpiar el token y actualizar el estado de autenticación
            await _tokenRepository.clearToken();
            sl<AuthBloc>().add(AuthLoggedOut());
          }
          handler.next(error);
        },
      ),
    );
  }

  // static BaseOptions baseOptions(String url) {
  //   // Map<String, dynamic> headers = Helper.getHeaders();

  //   return BaseOptions(
  //       baseUrl: url,
  //       validateStatus: (s) {
  //         return s! < 300;
  //       },
  //       headers: headers..removeWhere((key, value) => value == null),
  //       responseType: ResponseType.json);
  // }

  Dio get dio => _dio;
}
