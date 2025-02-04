// dio_client.dart
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioClient {
  final Dio _dio = Dio();

  DioClient() {
    _dio.options.baseUrl = 'http://192.168.100.184:3000';
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // final prefs = await SharedPreferences.getInstance();
          // final token = prefs.getString('auth_token');
          final token = null;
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

  Dio get dio => _dio;
}
