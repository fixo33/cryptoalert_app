import 'package:flutter/material.dart';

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

class EmailNotificationSettings extends StatelessWidget {
  const EmailNotificationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Email: user@example.com', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Acción para probar notificación
            },
            child: const Text('Probar Notificación'),
          ),
        ],
      ),
    );
  }
}

class SMSNotificationSettings extends StatelessWidget {
  const SMSNotificationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Número de teléfono',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextField(
            decoration: InputDecoration(
              hintText: 'Ingrese su número de teléfono',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Acción para probar notificación
            },
            child: const Text('Probar Notificación'),
          ),
        ],
      ),
    );
  }
}

class WebhookNotificationSettings extends StatelessWidget {
  const WebhookNotificationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Webhook URL',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextField(
            decoration: InputDecoration(
              hintText: 'Ingrese la URL del Webhook',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Acción para probar notificación
            },
            child: const Text('Probar Notificación'),
          ),
        ],
      ),
    );
  }
}

class SlackNotificationSettings extends StatelessWidget {
  const SlackNotificationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Token de Slack',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextField(
            decoration: InputDecoration(
              hintText: 'Ingrese el token de Slack',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Acción para probar notificación
            },
            child: const Text('Probar Notificación'),
          ),
        ],
      ),
    );
  }
}

class TelegramNotificationSettings extends StatelessWidget {
  const TelegramNotificationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Token de Telegram',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextField(
            decoration: InputDecoration(
              hintText: 'Ingrese el token de Telegram',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Acción para probar notificación
            },
            child: const Text('Probar Notificación'),
          ),
        ],
      ),
    );
  }
}

class DiscordNotificationSettings extends StatelessWidget {
  const DiscordNotificationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Webhook URL de Discord',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextField(
            decoration: InputDecoration(
              hintText: 'Ingrese la URL del Webhook de Discord',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              // Acción para probar notificación
            },
            child: const Text('Probar Notificación'),
          ),
        ],
      ),
    );
  }
}
