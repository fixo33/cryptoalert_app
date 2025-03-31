abstract class NotificationsApi {
  Future<void> sendTestEmail(String email);

  // Nuevo método para enviar notificación push de prueba
  Future<Map<String, dynamic>> sendTestPushNotification(String token);
}
