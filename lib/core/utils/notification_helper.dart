import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class NotificationHelper {
  static NotificationHelper? _instance;
  factory NotificationHelper() => _instance ??= NotificationHelper._internal();
  NotificationHelper._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings();

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
    );

    await _flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  Future<String?> _downloadAndSaveFile(String url, String fileName) async {
    try {
      final Directory directory = await getTemporaryDirectory();
      final String filePath = '${directory.path}/$fileName';
      final response = await http.get(Uri.parse(url));
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);
      return filePath;
    } catch (e) {
      return null;
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String? imageUrl,
    String? largeIcon,
  }) async {
    AndroidNotificationDetails androidDetails;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      // Descargamos la imagen remota para usarla como icono
      String? localImagePath =
          await _downloadAndSaveFile(imageUrl, 'notification_image');
      if (localImagePath != null) {
        androidDetails = AndroidNotificationDetails(
          'push_channel',
          'Push Notifications',
          channelDescription: 'Canal de notificaciones push',
          importance: Importance.max,
          priority: Priority.high,
          largeIcon: FilePathAndroidBitmap(localImagePath),
        );
      } else {
        androidDetails = const AndroidNotificationDetails(
          'push_channel',
          'Push Notifications',
          channelDescription: 'Canal de notificaciones push',
          importance: Importance.max,
          priority: Priority.high,
        );
      }
    } else {
      androidDetails = const AndroidNotificationDetails(
        'push_channel',
        'Push Notifications',
        channelDescription: 'Canal de notificaciones push',
        importance: Importance.max,
        priority: Priority.high,
      );
    }

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }
}
