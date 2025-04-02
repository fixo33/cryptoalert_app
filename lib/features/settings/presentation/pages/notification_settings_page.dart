import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/email_notification/email_notification_bloc.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/push_notification/push_notification_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'push_notification_settings.dart';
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
    return MultiBlocProvider(
      providers: [
        BlocProvider<PushNotificationBloc>(
          create: (context) => PushNotificationBloc(
            getDeviceTokenStatusUseCase: sl(),
            registerFirebaseTokenUseCase: sl(),
            sendTestPushNotificationUseCase: sl(),
          ),
        ),
        BlocProvider<EmailNotificationBloc>(
          create: (context) => EmailNotificationBloc(
            getSessionUseCase: sl(),
            sendTestEmailUseCase: sl(),
          ),
        ),
        // BlocProvider<SMSNotificationBloc>(
        //   create: (context) => SMSNotificationBloc(),
        // ),
        // BlocProvider<WebhookNotificationBloc>(
        //   create: (context) => WebhookNotificationBloc(),
        // ),
        // BlocProvider<SlackNotificationBloc>(
        //   create: (context) => SlackNotificationBloc(),
        // ),
        // BlocProvider<TelegramNotificationBloc>(
        //   create: (context) => TelegramNotificationBloc(),
        // ),
        // BlocProvider<DiscordNotificationBloc>(
        //   create: (context) => DiscordNotificationBloc(),
        // ),
      ],
      child: DefaultTabController(
        length: 7, // Incrementado de 6 a 7 tabs
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Configuración de Notificaciones'),
            bottom: const TabBar(
              tabs: [
                Tab(
                    icon: Icon(Icons
                        .notifications)), // Nuevo tab para notificaciones push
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
              PushNotificationSettings(), // Nuevo widget de notificaciones push
              EmailNotificationSettings(),
              SMSNotificationSettings(),
              WebhookNotificationSettings(),
              SlackNotificationSettings(),
              TelegramNotificationSettings(),
              DiscordNotificationSettings(),
            ],
          ),
        ),
      ),
    );
  }
}
