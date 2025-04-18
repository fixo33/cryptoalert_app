// notification_settings_page.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/features/settings/presentation/bloc/email_notification/email_notification_bloc.dart';
import 'package:tradevigil/features/settings/presentation/bloc/push_notification/push_notification_bloc.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'push_notification_settings.dart';
import 'email_notification_settings.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PushNotificationBloc>(
          create: (_) => PushNotificationBloc(
            getDeviceTokenStatusUseCase: sl(),
            registerFirebaseTokenUseCase: sl(),
            sendTestPushNotificationUseCase: sl(),
          ),
        ),
        BlocProvider<EmailNotificationBloc>(
          create: (_) => EmailNotificationBloc(
            getSessionUseCase: sl(),
            sendTestEmailUseCase: sl(),
          ),
        ),
      ],
      child: DefaultTabController(
        length: 2,
        child: FuturisticBackground(
          child: Scaffold(
            extendBodyBehindAppBar: true,
            // 1) Fondo degradado
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Column(
                children: [
                  // 2) AppBar con glassmorphism
                  SizedBox(
                    height: kToolbarHeight +
                        48, // altura suficiente para AppBar + TabBar
                    child: ClipRRect(
                      // borderRadius: const BorderRadius.vertical(
                      // bottom: Radius.circular(16)),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: AppBar(
                          backgroundColor: Colors.transparent,
                          elevation: 0,
                          title: const Text(
                            'Configuración de Notificaciones',
                            style: TextStyle(color: Colors.white),
                          ),
                          centerTitle: false,
                          leading: IconButton(
                            icon: const Icon(Icons.arrow_back,
                                color: Colors.white),
                            onPressed: () => NavigatorService.goBack(),
                          ),
                          bottom: TabBar(
                            indicator: const UnderlineTabIndicator(
                              borderSide: BorderSide(
                                width: 4.0, // Cambia el ancho aquí
                                color: Color(0xFF18FFFF), // Cyan
                              ),
                              insets: EdgeInsets.symmetric(
                                  horizontal:
                                      50.0), // Opcional: margen a los lados
                            ),
                            labelColor: const Color(0xFF18FFFF),
                            unselectedLabelColor: Colors.white70,
                            tabs: const [
                              Tab(icon: Icon(Icons.notifications_active)),
                              Tab(icon: Icon(Icons.email)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3) Contenido de las tabs
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: TabBarView(
                        children: const [
                          PushNotificationSettings(),
                          EmailNotificationSettings(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
