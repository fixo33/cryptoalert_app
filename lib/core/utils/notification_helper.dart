import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart' show Color;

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
    String? sound, // opcionalmente se puede pasar o dejar nulo
  }) async {
    // Si sound es nulo, lo obtenemos de las preferencias
    sound ??= await _getConfiguredSound();

    // Genera un canal único basado en el sonido seleccionado
    String channelId = 'push_channel';
    if (sound != null) {
      channelId = 'push_channel_$sound';
    }

    String icon = 'ic_stat_tradevigil';
    // String icon = 'ic_stat_tradevigil_2';

    AndroidNotificationDetails androidDetails;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      String? localImagePath =
          await _downloadAndSaveFile(imageUrl, 'notification_image');
      if (localImagePath != null) {
        androidDetails = AndroidNotificationDetails(
          channelId,
          'Push Notifications',
          channelDescription: 'Canal de notificaciones push',
          importance: Importance.max,
          priority: Priority.high,
          largeIcon: FilePathAndroidBitmap(localImagePath),
          icon: icon,
          sound:
              sound != null ? RawResourceAndroidNotificationSound(sound) : null,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 500, 200, 500]),
          playSound: true,
          enableLights: true,
          color: const Color.fromARGB(255, 255, 0, 0),
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
        );
      } else {
        androidDetails = AndroidNotificationDetails(
          channelId,
          'Push Notifications',
          channelDescription: 'Canal de notificaciones push',
          importance: Importance.max,
          priority: Priority.high,
          icon: icon,
          sound:
              sound != null ? RawResourceAndroidNotificationSound(sound) : null,
          enableVibration: true,
          vibrationPattern: Int64List.fromList([0, 500, 200, 500]),
          playSound: true,
          enableLights: true,
          color: const Color.fromARGB(255, 255, 0, 0),
          fullScreenIntent: true,
          category: AndroidNotificationCategory.alarm,
        );
      }
    } else {
      androidDetails = AndroidNotificationDetails(
        channelId,
        'Push Notifications',
        channelDescription: 'Canal de notificaciones push',
        importance: Importance.max,
        priority: Priority.high,
        icon: icon,
        sound:
            sound != null ? RawResourceAndroidNotificationSound(sound) : null,
        enableVibration: true,
        vibrationPattern: Int64List.fromList([0, 500, 200, 500]),
        playSound: true,
        enableLights: true,
        color: const Color.fromARGB(255, 255, 0, 0),
        fullScreenIntent: true,
        category: AndroidNotificationCategory.alarm,
      );
    }

    // Para iOS se necesita la extensión del archivo
    final DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      sound: sound != null ? '$sound.aiff' : null,
    );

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

  Future<String?> _getConfiguredSound() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('notification_sound');
  }
}
