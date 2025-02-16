import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:crypto_alert/features/alerts/presentation/pages/create_alert_page.dart';
import 'package:flutter/material.dart';

class CreateAlertNotificationsTab extends StatefulWidget {
  const CreateAlertNotificationsTab({super.key});

  @override
  State<CreateAlertNotificationsTab> createState() =>
      _CreateAlertNotificationsTabState();
}

class _CreateAlertNotificationsTabState
    extends State<CreateAlertNotificationsTab> {
  bool pushNotifications = false;
  bool emailNotifications = false;
  bool webhookNotifications = false;
  bool telegramNotifications = false;
  bool slackNotifications = false;

  void _updateNotificationCount() {
    int count = [
      pushNotifications,
      emailNotifications,
      webhookNotifications,
      telegramNotifications,
      slackNotifications
    ].where((notification) => notification).length;

    // Notificar al CreateAlertPage sobre el cambio en el contador
    (context.findAncestorStateOfType<CreateAlertPageState>())
        ?.updateNotificationCount(count);
  }

  // Método para extraer las notificaciones seleccionadas
  List<NotificationType> getSelectedNotifications() {
    final List<NotificationType> notifications = [];
    if (pushNotifications) notifications.add(NotificationType.PUSH);
    if (emailNotifications) notifications.add(NotificationType.EMAIL);
    if (webhookNotifications) notifications.add(NotificationType.WEBHOOK);
    if (telegramNotifications) notifications.add(NotificationType.TELEGRAM);
    if (slackNotifications) notifications.add(NotificationType.SLACK);
    return notifications;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Notificaciones',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        const SizedBox(height: 20),
        CheckboxListTile(
          title: const Text('Notificaciones Push',
              style: TextStyle(color: Colors.white)),
          subtitle: const Text(
              'Recibe notificaciones directamente en tu dispositivo.',
              style: TextStyle(color: Colors.white70)),
          value: pushNotifications,
          onChanged: (bool? value) {
            setState(() {
              pushNotifications = value ?? false;
              _updateNotificationCount();
            });
          },
          activeColor: Colors.blue,
          checkColor: Colors.white,
        ),
        CheckboxListTile(
          title:
              const Text('Enviar Email', style: TextStyle(color: Colors.white)),
          subtitle: const Text('Recibe alertas por correo electrónico.',
              style: TextStyle(color: Colors.white70)),
          value: emailNotifications,
          onChanged: (bool? value) {
            setState(() {
              emailNotifications = value ?? false;
              _updateNotificationCount();
            });
          },
          activeColor: Colors.blue,
          checkColor: Colors.white,
        ),
        CheckboxListTile(
          title: const Text('Webhook', style: TextStyle(color: Colors.white)),
          subtitle: const Text('Envía alertas a una URL específica.',
              style: TextStyle(color: Colors.white70)),
          value: webhookNotifications,
          onChanged: (bool? value) {
            setState(() {
              webhookNotifications = value ?? false;
              _updateNotificationCount();
            });
          },
          activeColor: Colors.blue,
          checkColor: Colors.white,
        ),
        CheckboxListTile(
          title: const Text('Telegram', style: TextStyle(color: Colors.white)),
          subtitle: const Text('Recibe alertas en tu cuenta de Telegram.',
              style: TextStyle(color: Colors.white70)),
          value: telegramNotifications,
          onChanged: (bool? value) {
            setState(() {
              telegramNotifications = value ?? false;
              _updateNotificationCount();
            });
          },
          activeColor: Colors.blue,
          checkColor: Colors.white,
        ),
        CheckboxListTile(
          title: const Text('Slack', style: TextStyle(color: Colors.white)),
          subtitle: const Text('Recibe alertas en tu canal de Slack.',
              style: TextStyle(color: Colors.white70)),
          value: slackNotifications,
          onChanged: (bool? value) {
            setState(() {
              slackNotifications = value ?? false;
              _updateNotificationCount();
            });
          },
          activeColor: Colors.blue,
          checkColor: Colors.white,
        ),
      ],
    );
  }
}
