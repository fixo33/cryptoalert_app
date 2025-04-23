import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_bloc.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_state.dart';
import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';

/// Widget que implementa un Scaffold personalizado para la aplicación.
///
/// Este widget proporciona una estructura base para las pantallas de la aplicación,
/// incluyendo manejo de autenticación y notificaciones de límite de alertas.
/// Permite la personalización del appBar, bottomNavigationBar y floatingActionButton.
class MainScaffold extends StatelessWidget {
  /// El contenido principal del scaffold
  final Widget body;

  /// Barra superior de la aplicación (opcional)
  final PreferredSizeWidget? appBar;

  /// Botón flotante (opcional)
  final Widget? floatingActionButton;

  /// Barra de navegación inferior (opcional)
  final Widget? bottomNavigationBar;

  /// Posición del botón flotante (opcional)
  final FloatingActionButtonLocation? floatingActionButtonLocation;

  const MainScaffold({
    Key? key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.floatingActionButtonLocation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final bool isAuthenticated = authState is Authenticated;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: appBar,
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(child: body),
            ],
          ),
          // Posicionamos el aviso en la parte inferior pero encima de la navegación
          if (isAuthenticated)
            Positioned(
              bottom: 80, // Ajusta esta altura según necesites
              left: 16,
              right: 16,
              child: BlocBuilder<AlertLimitBloc, AlertLimitState>(
                builder: (context, state) {
                  if (state is AlertLimitReached) {
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A), // Fondo más oscuro
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.red.shade900,
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.red.shade900.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.red,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Has alcanzado el límite de alertas (${state.status.alertsUsed}/${state.status.alertLimit})',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              NavigatorService.pushNamed(Routes.plans);
                            },
                            style: TextButton.styleFrom(
                              backgroundColor:
                                  Colors.cyanAccent.withOpacity(0.1),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text(
                              'Actualizar',
                              style: TextStyle(
                                color: Colors.cyanAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
        ],
      ),
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: floatingActionButtonLocation,
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
