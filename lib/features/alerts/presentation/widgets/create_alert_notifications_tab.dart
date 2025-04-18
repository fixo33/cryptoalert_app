import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alert_form_bloc/alert_form_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreateAlertNotificationsTab extends StatefulWidget {
  const CreateAlertNotificationsTab({super.key});

  @override
  State<CreateAlertNotificationsTab> createState() =>
      _CreateAlertNotificationsTabState();
}

class _CreateAlertNotificationsTabState
    extends State<CreateAlertNotificationsTab> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AlertFormBloc, AlertFormState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notificaciones',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 20),
            _buildNotificationCheckbox(
              context,
              NotificationType.PUSH,
              'Notificaciones Push',
              'Recibe notificaciones directamente en tu dispositivo.',
              state.selectedNotifications.contains(NotificationType.PUSH),
            ),
            _buildNotificationCheckbox(
              context,
              NotificationType.EMAIL,
              'Notificaciones Email',
              'Recibe notificaciones por correo electrónico.',
              state.selectedNotifications.contains(NotificationType.EMAIL),
            ),
            // _buildNotificationCheckbox(
            //   context,
            //   NotificationType.WEBHOOK,
            //   'Notificaciones Webhook',
            //   'Recibe notificaciones a través de webhook.',
            //   state.selectedNotifications.contains(NotificationType.WEBHOOK),
            // ),
            // _buildNotificationCheckbox(
            //   context,
            //   NotificationType.TELEGRAM,
            //   'Notificaciones Telegram',
            //   'Recibe notificaciones en Telegram.',
            //   state.selectedNotifications.contains(NotificationType.TELEGRAM),
            // ),
            // _buildNotificationCheckbox(
            //   context,
            //   NotificationType.SLACK,
            //   'Notificaciones Slack',
            //   'Recibe notificaciones en Slack.',
            //   state.selectedNotifications.contains(NotificationType.SLACK),
            // ),
          ],
        );
      },
    );
  }

  Widget _buildNotificationCheckbox(
    BuildContext context,
    NotificationType type,
    String title,
    String subtitle,
    bool isSelected,
  ) {
    return CheckboxListTile(
      title: Text(title, style: const TextStyle(color: Colors.white)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white70)),
      value: isSelected,
      onChanged: (value) {
        if (value != null) {
          final currentState = context.read<AlertFormBloc>().state;
          final updatedNotifications = List<NotificationType>.from(
            currentState.selectedNotifications,
          );

          if (value) {
            updatedNotifications.add(type);
          } else {
            updatedNotifications.remove(type);
          }

          context.read<AlertFormBloc>().add(
                NotificationsChangedEvent(updatedNotifications),
              );
        }
      },
      activeColor: Colors.blue,
      checkColor: Colors.white,
    );
  }
}
