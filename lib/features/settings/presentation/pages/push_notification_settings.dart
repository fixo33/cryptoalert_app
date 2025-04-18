// push_notification_settings.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/core/styles/styles.dart';
import 'package:tradevigil/core/utils/snackbar_helper.dart';
import 'package:tradevigil/core/utils/notification_helper.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/features/settings/presentation/bloc/push_notification/push_notification_bloc.dart';
import 'package:tradevigil/features/settings/presentation/bloc/push_notification/push_notification_event.dart';
import 'package:tradevigil/features/settings/presentation/bloc/push_notification/push_notification_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PushNotificationSettings extends StatefulWidget {
  const PushNotificationSettings({super.key});

  @override
  State<PushNotificationSettings> createState() =>
      _PushNotificationSettingsState();
}

class _PushNotificationSettingsState extends State<PushNotificationSettings> {
  bool _isSendingTest = false;
  String? _selectedSound;
  final List<Map<String, String?>> _soundOptions = [
    {'label': 'System Sound', 'sound': null},
    {'label': 'Sound 1', 'sound': 'alert1'},
    {'label': 'Sound 2', 'sound': 'alert2'},
    {'label': 'Sound 3', 'sound': 'alert3'},
    {'label': 'Sound 4', 'sound': 'alert4'},
    {'label': 'Sound 5', 'sound': 'alert5'},
    {'label': 'Sound 6', 'sound': 'alert6'}
  ];

  @override
  void initState() {
    super.initState();
    context.read<PushNotificationBloc>().add(CheckTokenStatusEvent());
    _loadSelectedSound();
  }

  Future<void> _loadSelectedSound() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _selectedSound = prefs.getString('notification_sound'));
  }

  Future<void> _saveSelectedSound(String? sound) async {
    final prefs = await SharedPreferences.getInstance();
    if (sound == null)
      await prefs.remove('notification_sound');
    else
      await prefs.setString('notification_sound', sound);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PushNotificationBloc, PushNotificationState>(
      listener: (ctx, state) {
        if (state is PushNotificationError) {
          SnackbarHelper.showErrorSnackbar(state.message);
          setState(() => _isSendingTest = false);
        }
        if (state is TestNotificationSent) {
          SnackbarHelper.showSuccessSnackbar('Notificación de prueba enviada');
          setState(() => _isSendingTest = false);
        }
        if (state is TokenRegistered && state.success) {
          SnackbarHelper.showSuccessSnackbar('Push configurado correctamente');
        }
      },
      builder: (ctx, state) {
        final isLoading = state is PushNotificationLoading;
        bool configured = false;
        String status = '';
        if (state is TokenStatusChecked) {
          configured = state.isFullyConfigured;
          status = state.isFullyConfigured
              ? 'Listo para recibir push'
              : 'Dispositivo no registrado';
        } else if (state is PushPermissionChecked) {
          configured = state.hasPermission;
          status = state.hasPermission
              ? 'Permisos concedidos'
              : 'Permisos denegados';
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Título
              Row(
                children: const [
                  Icon(Icons.notifications_active,
                      size: 28, color: Color(0xFF18FFFF)),
                  SizedBox(width: 12),
                  Text('Notificaciones Push',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 16),

              // Estado + botón
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      border: Border.all(
                          color: configured
                              ? Colors.greenAccent
                              : Colors.redAccent,
                          width: 1.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          configured ? 'Push Activado' : 'Push Desactivado',
                          style: TextStyle(
                            color: configured
                                ? Colors.greenAccent
                                : Colors.redAccent,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(status,
                            style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: isLoading
                                ? null
                                : () => _togglePush(ctx, configured),
                            icon: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : Icon(
                                    configured
                                        ? Icons.refresh
                                        : Icons.notifications_active,
                                    color: Colors.white),
                            label: Text(
                              configured ? 'Actualizar' : 'Habilitar Push',
                              style: labelStyle,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Colors.cyanAccent.withOpacity(0.2),
                              side: BorderSide(
                                  color: const Color(0xFF18FFFF), width: 1.2),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),

              if (configured) ...[
                const SizedBox(height: 24),
                // Prueba de notificación
                _buildTestSection(isLoading),
                const SizedBox(height: 24),
                // Selección de sonido
                _buildSoundSection(),
              ],
            ],
          ),
        );
      },
    );
  }

  void _togglePush(BuildContext ctx, bool configured) {
    if (configured) {
      ctx.read<PushNotificationBloc>().add(CheckTokenStatusEvent());
    } else {
      ctx
          .read<PushNotificationBloc>()
          .add(const ToggleNotificationsEvent(enable: true));
    }
  }

  Widget _buildTestSection(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Enviar prueba',
            style: TextStyle(color: Colors.white, fontSize: 18)),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed:
                isLoading || _isSendingTest ? null : () => _sendTest(context),
            icon: isLoading || _isSendingTest
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.send, color: Colors.white),
            label: Text(
              'Notificación de Prueba',
              style: labelStyle,
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyanAccent.withOpacity(0.2),
              side: BorderSide(color: const Color(0xFF18FFFF), width: 1.2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSoundSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(_soundOptions.length, (i) {
        final opt = _soundOptions[i];
        final sel = opt['sound'] == _selectedSound;
        return ListTile(
          leading: Icon(
            sel ? Icons.radio_button_checked : Icons.radio_button_unchecked,
            color: const Color(0xFF18FFFF),
          ),
          title: Text(opt['label']!,
              style: TextStyle(color: sel ? Colors.white : Colors.white70)),
          onTap: () {
            setState(() => _selectedSound = opt['sound']);
            _saveSelectedSound(_selectedSound);
          },
        );
      }),
    );
  }

  Future<void> _sendTest(BuildContext context) async {
    setState(() => _isSendingTest = true);
    sl<NotificationHelper>().showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Prueba',
      body: 'Este es un test',
      sound: _selectedSound,
    );
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isSendingTest = false);
    SnackbarHelper.showSuccessSnackbar('¡Enviada!');
  }
}
