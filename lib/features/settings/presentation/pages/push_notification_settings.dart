import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/utils/notification_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crypto_alert/core/utils/snackbar_helper.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/push_notification/push_notification_bloc.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/push_notification/push_notification_event.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/push_notification/push_notification_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PushNotificationSettings extends StatefulWidget {
  const PushNotificationSettings({super.key});

  @override
  State<PushNotificationSettings> createState() =>
      _PushNotificationSettingsState();
}

class _PushNotificationSettingsState extends State<PushNotificationSettings> {
  bool _isSendingTest = false;
  String? _selectedSound; // Variable para almacenar el sonido seleccionado

  // Lista de opciones de sonido
  final List<Map<String, String?>> _soundOptions = [
    {'label': 'Sonido del sistema', 'sound': null},
    {'label': 'Alerta 1', 'sound': 'alert1'},
    {'label': 'Alerta 2', 'sound': 'alert2'},
    {'label': 'Alerta 3', 'sound': 'alert3'},
    {'label': 'Alerta 4', 'sound': 'alert4'},
    {'label': 'Alerta 5', 'sound': 'alert5'},
    {'label': 'Alerta 6', 'sound': 'alert6'},
  ];

  @override
  void initState() {
    super.initState();
    context.read<PushNotificationBloc>().add(CheckTokenStatusEvent());
    _loadSelectedSound();
  }

  // Cargar el sonido seleccionado desde SharedPreferences
  Future<void> _loadSelectedSound() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedSound = prefs.getString('notification_sound');
    });
  }

  // Guardar el sonido seleccionado en SharedPreferences
  Future<void> _saveSelectedSound(String? sound) async {
    final prefs = await SharedPreferences.getInstance();
    if (sound == null) {
      await prefs.remove('notification_sound');
    } else {
      await prefs.setString('notification_sound', sound);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PushNotificationBloc, PushNotificationState>(
      listener: (context, state) {
        if (state is PushNotificationError) {
          SnackbarHelper.showErrorSnackbar(state.message);
          setState(() {
            _isSendingTest = false;
          });
        }
        if (state is TestNotificationSent) {
          SnackbarHelper.showSuccessSnackbar(
            'Notificación de prueba enviada correctamente',
          );
          setState(() {
            _isSendingTest = false;
          });
        }
        if (state is TokenRegistered && state.success) {
          SnackbarHelper.showSuccessSnackbar(
            'Notificaciones push configuradas correctamente',
          );
        }
      },
      builder: (context, state) {
        final bool isLoading = state is PushNotificationLoading;
        bool isConfigured = false;
        String statusMessage = '';

        if (state is TokenStatusChecked) {
          isConfigured = state.isFullyConfigured;
          statusMessage = _getStatusMessage(state);
        } else if (state is PushPermissionChecked) {
          isConfigured = state.hasPermission;
          statusMessage = state.hasPermission
              ? 'Permisos concedidos'
              : 'Permisos no concedidos';
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Encabezado con ícono más grande
                Row(
                  children: [
                    const Icon(Icons.notifications_active, size: 28),
                    const SizedBox(width: 12),
                    const Text('Notificaciones Push',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 20),

                // Estado y botón principal en una Card para destacar
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatusContainer(isConfigured, statusMessage),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: isLoading
                                ? null
                                : () => _handleSetupNotifications(
                                    context, isConfigured),
                            icon: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))
                                : Icon(isConfigured
                                    ? Icons.refresh
                                    : Icons.notifications_active),
                            label: Text(isConfigured
                                ? 'Actualizar Configuración'
                                : 'Habilitar Notificaciones Push'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (isConfigured) ...[
                  const SizedBox(height: 24),
                  // Sección de pruebas
                  _buildTestNotificationSection(isLoading),

                  const SizedBox(height: 24),
                  // Sección de sonidos
                  _buildSoundSelectionCard(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusContainer(bool isConfigured, String statusMessage) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isConfigured
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isConfigured ? Colors.green : Colors.red,
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isConfigured ? Icons.check_circle : Icons.error,
            color: isConfigured ? Colors.green : Colors.red,
            size: 28,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isConfigured
                      ? 'Notificaciones activadas'
                      : 'Notificaciones desactivadas',
                  style: TextStyle(
                    color: isConfigured ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  statusMessage,
                  style: TextStyle(
                    color: isConfigured
                        ? Colors.green.shade800
                        : Colors.red.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestNotificationSection(bool isLoading) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.send, color: Colors.blue),
                SizedBox(width: 8),
                Text(
                  'Probar notificaciones',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Envía una notificación de prueba para verificar que todo funciona correctamente. Se utilizará el sonido seleccionado.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (_isSendingTest || isLoading)
                    ? null
                    : () => _sendTestNotification(context),
                icon: _isSendingTest
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.notifications_active),
                label: const Text('Enviar Notificación de Prueba'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSoundSelectionCard() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera mejorada con ícono
            Row(
              children: const [
                Icon(Icons.music_note, color: Colors.purple),
                SizedBox(width: 8),
                Text(
                  'Sonido de notificación',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Opción para previsualizar el sonido actual
            if (_selectedSound != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Reproducir sonido seleccionado'),
                  onPressed: () {
                    // Aquí podrías reproducir el sonido actual para previsualizar
                    // Necesitarías usar un plugin como audioplayers para reproducir desde la carpeta raw
                  },
                ),
              ),
            // Lista de opciones de sonido mejorada
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _soundOptions.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final option = _soundOptions[index];
                final bool isSelected = option['sound'] == _selectedSound;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  leading: Icon(
                    isSelected ? Icons.check_circle : Icons.music_note,
                    color: isSelected ? Colors.green : Colors.grey,
                  ),
                  title: Text(option['label']!),
                  trailing: IconButton(
                    icon: const Icon(Icons.play_circle_outline),
                    onPressed: () {
                      // Reproducir este sonido para previsualizar
                    },
                    tooltip: 'Previsualizar sonido',
                  ),
                  selected: isSelected,
                  selectedTileColor: Colors.green.withOpacity(0.05),
                  onTap: () {
                    setState(() {
                      _selectedSound = option['sound'];
                    });
                    _saveSelectedSound(_selectedSound);

                    // Opcional: mostrar feedback de guardado
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content:
                            Text('Sonido "${option['label']!}" seleccionado'),
                        duration: const Duration(seconds: 1),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusMessage(TokenStatusChecked state) {
    if (!state.hasPermission) {
      return 'Permisos de notificaciones no concedidos';
    }
    if (!state.isFullyRegistered) {
      return 'Dispositivo no registrado para recibir notificaciones';
    }
    if (!state.tokenStatus.isActive) {
      return 'Notificaciones desactivadas';
    }
    return 'Notificaciones configuradas correctamente';
  }

  Future<void> _handleSetupNotifications(
      BuildContext context, bool isConfigured) async {
    if (isConfigured) {
      context.read<PushNotificationBloc>().add(CheckTokenStatusEvent());
      return;
    }
    final bloc = context.read<PushNotificationBloc>();
    bloc.add(const ToggleNotificationsEvent(enable: true));
  }

  void _sendTestNotification(BuildContext context) {
    setState(() {
      _isSendingTest = true;
    });

    // Mostrar un mensaje de cargando
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Enviando notificación de prueba...'),
        duration: Duration(seconds: 1),
      ),
    );

    // Enviar la notificación con el sonido seleccionado
    sl<NotificationHelper>().showNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: 'Notificación de prueba',
      body: 'Bitcoin just went above 💲32,500 on 🔶 Binance',
      sound: _selectedSound,
      imageUrl: 'https://cryptologos.cc/logos/bitcoin-btc-logo.png',
    );

    // Si no estás esperando respuesta del backend, marca como terminado después de un delay
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _isSendingTest = false;
      });
    });
  }
}
