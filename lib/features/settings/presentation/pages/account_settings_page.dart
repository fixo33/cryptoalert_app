import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/routes/app_routes.dart';
import 'package:crypto_alert/core/utils/navigator_service.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/account_settings_bloc.dart';
import 'package:crypto_alert/shared/domain/repositories/token_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'change_password_page.dart'; // Importar la nueva página

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  @override
  void initState() {
    super.initState();
    _checkAuthentication();
  }

  void _checkAuthentication() {
    final authBloc = BlocProvider.of<AuthBloc>(context);
    if (authBloc.state is! Authenticated) {
      // Si no está autenticado, redirigir a la página de login
      Future.microtask(
          () => NavigatorService.pushReplacementNamed(Routes.login));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          sl<AccountSettingsBloc>()..add(LoadAccountSettings()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Configuración de la cuenta'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: BlocBuilder<AccountSettingsBloc, AccountSettingsState>(
            builder: (context, state) {
              if (state is AccountSettingsLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is AccountSettingsLoaded) {
                return ListView(
                  children: [
                    Text('Email: ${state.email}',
                        style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Plan actual: ${state.plan}',
                          style: const TextStyle(fontSize: 18),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            // Acción para actualizar plan
                            NavigatorService.pushNamed(Routes.plans);
                          },
                          child: const Text('Actualizar Plan'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const ChangePasswordPage()),
                        );
                      },
                      child: const Text('Cambiar Contraseña'),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        // Acción para eliminar cuenta
                      },
                      child: const Text('Eliminar Cuenta'),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        // Elimina el token de forma persistente
                        await sl<TokenRepository>().clearToken();
                        // Actualiza el estado global de autenticación a no autenticado
                        sl<AuthBloc>().add(AuthLoggedOut());
                        // Redirige a la pantalla de login
                        NavigatorService.pushNamedAndRemoveUntil(Routes.login);
                      },
                      child: const Text('Cerrar Sesión'),
                    ),
                  ],
                );
              } else if (state is AccountSettingsError) {
                return Center(child: Text('Error: ${state.message}'));
              } else {
                return const Center(child: Text('Unknown state'));
              }
            },
          ),
        ),
      ),
    );
  }
}
