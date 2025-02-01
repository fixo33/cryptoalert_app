import 'package:flutter/material.dart';
import 'email_notification_settings.dart';
import 'sms_notification_settings.dart';
import 'webhook_notification_settings.dart';
import 'slack_notification_settings.dart';
import 'telegram_notification_settings.dart';
import 'discord_notification_settings.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Configuración de Notificaciones'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.email)),
              Tab(icon: Icon(Icons.sms)),
              Tab(icon: Icon(Icons.link)),
              Tab(icon: Icon(Icons.abc)),
              Tab(icon: Icon(Icons.telegram)),
              Tab(icon: Icon(Icons.discord)),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            EmailNotificationSettings(),
            SMSNotificationSettings(),
            WebhookNotificationSettings(),
            SlackNotificationSettings(),
            TelegramNotificationSettings(),
            DiscordNotificationSettings(),
          ],
        ),
      ),
    );
  }
}
