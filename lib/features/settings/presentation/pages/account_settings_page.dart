import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/settings/presentation/bloc/account_settings_bloc.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_bloc.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_event.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_state.dart';
import 'package:tradevigil/shared/domain/repositories/token_repository.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  @override
  void initState() {
    super.initState();
    final authBloc = BlocProvider.of<AuthBloc>(context);
    if (authBloc.state is! Authenticated) {
      Future.microtask(
          () => NavigatorService.pushReplacementNamed(Routes.login));
    } else {
      // Disparar el evento para obtener el límite de alertas
      context.read<AlertLimitBloc>().add(CheckAlertLimitEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return FuturisticBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Configuración de Cuenta',
              style: TextStyle(color: Colors.white)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => NavigatorService.goBack(),
          ),
        ),
        // Fondo degradado oscuro
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: BlocProvider(
              create: (_) =>
                  sl<AccountSettingsBloc>()..add(LoadAccountSettings()),
              child: BlocBuilder<AccountSettingsBloc, AccountSettingsState>(
                builder: (context, state) {
                  if (state is AccountSettingsLoading) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: Colors.cyanAccent));
                  } else if (state is AccountSettingsLoaded) {
                    return Column(
                      children: [
                        // Glassmorphism card
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.grey.withOpacity(0.10),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                    color: Colors.cyanAccent.withOpacity(0.6),
                                    width: 1.2),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Email
                                  Text(
                                    state.email,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 18),
                                  ),
                                  const SizedBox(height: 20),
                                  // Plan actual + botón actualizar
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Plan: ${state.plan}',
                                        style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 16),
                                      ),
                                      ElevatedButton(
                                        onPressed: () =>
                                            NavigatorService.pushNamed(
                                                Routes.plans),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.cyanAccent
                                              .withOpacity(0.2),
                                          side: BorderSide(
                                              color: Colors.cyanAccent,
                                              width: 1.2),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8)),
                                        ),
                                        child: const Text('Actualizar Plan',
                                            style:
                                                TextStyle(color: Colors.white)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  // Uso + progress bar
                                  BlocBuilder<AlertLimitBloc, AlertLimitState>(
                                    builder: (context, alertState) {
                                      double usagePercent = 0.0;
                                      String usageText = '0/0';

                                      if (alertState is AlertLimitOk ||
                                          alertState is AlertLimitReached) {
                                        final status = alertState
                                                is AlertLimitOk
                                            ? alertState.status
                                            : (alertState as AlertLimitReached)
                                                .status;
                                        usagePercent = (status.alertsUsed /
                                                status.alertLimit)
                                            .clamp(0.0, 1.0);
                                        usageText =
                                            '${status.alertsUsed}/${status.alertLimit}';
                                      }

                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('Uso: $usageText',
                                              style: const TextStyle(
                                                  color: Colors.white60)),
                                          const SizedBox(height: 6),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            child: LinearProgressIndicator(
                                              value: usagePercent,
                                              minHeight: 8,
                                              backgroundColor: Colors.white10,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                      Colors.cyanAccent),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Opciones secundarias
                        _buildOption(
                          icon: Icons.lock,
                          label: 'Cambiar Contraseña',
                          onTap: () =>
                              NavigatorService.pushNamed(Routes.changePassword),
                        ),
                        const SizedBox(height: 16),
                        _buildOption(
                          icon: Icons.delete_forever,
                          label: 'Eliminar Cuenta',
                          iconColor: Colors.redAccent,
                          onTap: () {
                            // TODO: evento eliminar cuenta
                          },
                        ),
                        const Spacer(),
                        // Cerrar sesión al final
                        ElevatedButton.icon(
                          onPressed: () async {
                            await sl<TokenRepository>().clearToken();
                            sl<AuthBloc>().add(AuthLoggedOut());
                            NavigatorService.pushNamedAndRemoveUntil(
                                Routes.login);
                          },
                          icon: const Icon(Icons.logout, color: Colors.white),
                          label: const Text('Cerrar Sesión',
                              style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black.withOpacity(0.4),
                            side: BorderSide(
                                color: Colors.cyanAccent.withOpacity(0.6),
                                width: 1.2),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14, horizontal: 20),
                          ),
                        ),
                      ],
                    );
                  } else if (state is AccountSettingsError) {
                    return Center(
                        child: Text('Error: ${state.message}',
                            style: const TextStyle(color: Colors.red)));
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String label,
    Color iconColor = Colors.cyanAccent,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: Colors.cyanAccent.withOpacity(0.4), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(width: 12),
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 16)),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios,
                color: Colors.white38, size: 16),
          ],
        ),
      ),
    );
  }
}
