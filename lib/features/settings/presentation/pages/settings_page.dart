import 'package:flutter/material.dart';
import 'account_settings_page.dart';
import 'general_settings_page.dart';
import 'notification_settings_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuraciones'),
      ),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Configuración de la cuenta'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AccountSettingsPage()),
              );
            },
          ),
          ListTile(
            title: const Text('Configuraciones generales'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GeneralSettingsPage()),
              );
            },
          ),
          ListTile(
            title: const Text('Configuración de notificaciones'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const NotificationSettingsPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
