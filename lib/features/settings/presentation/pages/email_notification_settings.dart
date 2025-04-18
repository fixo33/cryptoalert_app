// email_notification_settings.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/styles/styles.dart';
import 'package:tradevigil/core/utils/snackbar_helper.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/settings/presentation/bloc/email_notification/email_notification_bloc.dart';
import 'package:tradevigil/features/settings/presentation/bloc/email_notification/email_notification_event.dart';
import 'package:tradevigil/features/settings/presentation/bloc/email_notification/email_notification_state.dart';
import 'package:tradevigil/data/models/user.dart';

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
    final auth = sl<AuthBloc>().state;
    if (auth is Authenticated) currentUser = auth.authResponse.user;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EmailNotificationBloc, EmailNotificationState>(
      listener: (ctx, state) {
        if (state is EmailNotificationError) {
          SnackbarHelper.showErrorSnackbar(state.message);
        }
        if (state is EmailNotificationSendSuccess) {
          SnackbarHelper.showSuccessSnackbar('Email enviado');
        }
      },
      builder: (ctx, state) {
        final hasEmail = currentUser.email?.isNotEmpty == true;
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize:
                MainAxisSize.min, // <-- añadido para evitar problemas con flex
            children: [
              // Cabecera
              Row(
                children: const [
                  Icon(Icons.email, size: 28, color: Color(0xFF18FFFF)),
                  SizedBox(width: 12),
                  Text('Notificaciones Email',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 16),
              // Email actual
              Text(
                'Email: ${currentUser.email ?? "No configurado"}',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 24),
              // Botón prueba
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: hasEmail && state is! EmailNotificationLoading
                      ? () => ctx.read<EmailNotificationBloc>().add(
                            SendTestEmailEvent(email: currentUser.email!),
                          )
                      : null,
                  icon: state is EmailNotificationLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.send, color: Colors.white),
                  label: Text(
                    'Enviar Email de Prueba',
                    style: labelStyle,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hasEmail
                        ? Colors.cyanAccent.withOpacity(0.2)
                        : Colors.white10,
                    side:
                        BorderSide(color: const Color(0xFF18FFFF), width: 1.2),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                hasEmail ? 'Configurado' : 'No configurado',
                style: TextStyle(
                  color: hasEmail ? Colors.greenAccent : Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
