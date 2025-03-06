import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeviceUtils {
  static Future<String> getDeviceId() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    String deviceId = "";

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceId = androidInfo.id; // Android ID - Identificador persistente
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceId = iosInfo.identifierForVendor ?? ""; // Vendor ID en iOS
      }

      // Si por alguna razón no se obtuvo el ID, generar uno y guardarlo
      if (deviceId.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        deviceId = prefs.getString('device_id') ?? '';

        if (deviceId.isEmpty) {
          deviceId = DateTime.now().millisecondsSinceEpoch.toString();
          await prefs.setString('device_id', deviceId);
        }
      }

      return deviceId;
    } catch (e) {
      // Fallback: generar un ID basado en timestamp
      final prefs = await SharedPreferences.getInstance();
      deviceId = prefs.getString('device_id') ?? '';

      if (deviceId.isEmpty) {
        deviceId = DateTime.now().millisecondsSinceEpoch.toString();
        await prefs.setString('device_id', deviceId);
      }

      return deviceId;
    }
  }

  static Future<String> getPlatformName() async {
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'unknown';
  }
}
