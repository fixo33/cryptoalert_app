import 'package:crypto_alert/core/network/dio_client.dart';
import 'package:crypto_alert/core/network/error/exceptions.dart';
import 'package:crypto_alert/features/notifications/data/data_sources/notifications_api.dart';
import 'package:dio/dio.dart';

class NotificationsApiImpl implements NotificationsApi {
  final DioClient _dioClient;

  NotificationsApiImpl(this._dioClient);

  @override
  Future<void> sendTestEmail(String email) async {
    try {
      await _dioClient.dio
          .post('/notifications/test-email', data: {'email': email});
    } on DioException catch (e) {
      throw ServerException(
          e.response?.data['message'] ?? 'Error al enviar el correo de prueba',
          e.response?.statusCode);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(e.toString(), null);
    }
  }
}
