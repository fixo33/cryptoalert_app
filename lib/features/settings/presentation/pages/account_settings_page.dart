import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:crypto_alert/shared/domain/repositories/token_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'change_password_page.dart'; // Importar la nueva página

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de la cuenta'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const Text('Email: user@example.com',
                style: TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Plan actual: Hobby',
                    style: TextStyle(fontSize: 18)),
                ElevatedButton(
                  onPressed: () {
                    // Acción para actualizar plan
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
                Navigator.pushReplacementNamed(context, '/alerts');
              },
              child: const Text('Cerrar Sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
