import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/data/models/user.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/auth_bloc.dart';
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
  late User currentUser = User();
  @override
  void initState() {
    super.initState();
    context.read<EmailNotificationBloc>().add(GetUserSessionEvent());

    final authState = sl<AuthBloc>().state;
    if (authState is Authenticated) {
      currentUser = authState.authResponse.user;
    }
  }

  @override
  Widget build(BuildContext context) {
    bool hasEmail = currentUser.email != null && currentUser.email!.isNotEmpty;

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
        // if (state is EmailNotificationLoading) {
        //   return const Center(child: CircularProgressIndicator());
        // }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Email: ${currentUser.email}',
                  style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 20),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: state is EmailNotificationLoading
                        ? null
                        : () {
                            if (currentUser.email == null ||
                                currentUser.email!.isEmpty) {
                              SnackbarHelper.showErrorSnackbar(
                                  context, 'Email no configurado');
                              return;
                            }
                            context.read<EmailNotificationBloc>().add(
                                SendTestEmailEvent(email: currentUser.email!));
                          },
                    child: const Text('Probar Notificación'),
                  ),
                  const SizedBox(width: 20),
                  Text(
                    hasEmail ? 'Configurado' : 'No Configurado',
                    style: TextStyle(
                      color: hasEmail ? Colors.green : Colors.red,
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
