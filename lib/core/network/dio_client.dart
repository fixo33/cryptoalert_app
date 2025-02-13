// dio_client.dart
import 'package:crypto_alert/shared/domain/repositories/token_repository.dart';
import 'package:dio/dio.dart';

class DioClient {
  final Dio _dio = Dio();
  final TokenRepository _tokenRepository;

  static void initDio() {}

  DioClient(this._tokenRepository) {
    _dio.options.baseUrl = 'http://192.168.100.184:3000';
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // final prefs = await SharedPreferences.getInstance();
          // final token = prefs.getString('auth_token');
          final token = await _tokenRepository.fetchToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401) {
            // Lógica para refresh token aquí
          }
          return handler.next(error);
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
