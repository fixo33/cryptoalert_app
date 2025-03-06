import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crypto_alert/core/utils/snackbar_helper.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/email_notification/email_notification_bloc.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/email_notification/email_notification_event.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/email_notification/email_notification_state.dart';

class EmailNotificationSettings extends StatefulWidget {
  const EmailNotificationSettings({super.key});

  @override
  State<EmailNotificationSettings> createState() =>
      _EmailNotificationSettingsState();
}

class _EmailNotificationSettingsState extends State<EmailNotificationSettings> {
  @override
  void initState() {
    super.initState();
    context.read<EmailNotificationBloc>().add(GetUserSessionEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EmailNotificationBloc, EmailNotificationState>(
      listener: (context, state) {
        if (state is EmailNotificationError) {
          SnackbarHelper.showErrorSnackbar(context, state.message);
        }
        if (state is EmailNotificationSendSuccess) {
          SnackbarHelper.showSuccessSnackbar(
            context,
            'Email de prueba enviado correctamente',
          );
        }
      },
      builder: (context, state) {
        if (state is EmailNotificationLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        String email = '';
        bool isLoaded = false;

        if (state is UserSessionLoaded) {
          email = state.user.email ?? '';
          isLoaded = true;
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Email: ${isLoaded ? email : "Cargando..."}',
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 20),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: isLoaded
                        ? () {
                            context
                                .read<EmailNotificationBloc>()
                                .add(SendTestEmailEvent(email: email));
                          }
                        : null,
                    child: const Text('Probar Notificación'),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    isLoaded ? 'Configurado' : 'No Configurado',
                    style: TextStyle(
                      color: isLoaded ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
