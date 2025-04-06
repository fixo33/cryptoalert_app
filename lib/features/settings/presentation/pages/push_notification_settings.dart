import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/utils/notification_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crypto_alert/core/utils/snackbar_helper.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/push_notification/push_notification_bloc.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/push_notification/push_notification_event.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/push_notification/push_notification_state.dart';

class PushNotificationSettings extends StatefulWidget {
  const PushNotificationSettings({super.key});

  @override
  State<PushNotificationSettings> createState() =>
      _PushNotificationSettingsState();
}

class _PushNotificationSettingsState extends State<PushNotificationSettings> {
  bool _isSendingTest = false;

  @override
  void initState() {
    super.initState();
    context.read<PushNotificationBloc>().add(CheckTokenStatusEvent());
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Notificaciones Push',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isConfigured
                      ? Colors.green.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isConfigured ? Colors.green : Colors.red,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isConfigured ? Icons.check_circle : Icons.error,
                      color: isConfigured ? Colors.green : Colors.red,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        statusMessage,
                        style: TextStyle(
                          color: isConfigured ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoading
                      ? null
                      : () => _handleSetupNotifications(context, isConfigured),
                  icon: isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(isConfigured
                          ? Icons.refresh
                          : Icons.notifications_active),
                  label: Text(isConfigured
                      ? 'Actualizar Configuración'
                      : 'Habilitar Notificaciones Push'),
                ),
              ),
              const SizedBox(height: 12),
              if (isConfigured)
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
                        : const Icon(Icons.send),
                    label: const Text('Enviar Notificación de Prueba',
                        style: TextStyle(color: Colors.purple)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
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
    // Puedes configurar el id, título, cuerpo e incluso pasar una URL de imagen para probar el estilo
    // sl<NotificationHelper>().showNotification(
    //   id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    //   title: 'Notificación de prueba',
    //   body: 'Bitcoin just went above 💲32,500 on 🔶 Binance',
    //   // imageUrl:
    //   // 'http://192.168.100.184:3000/pairs/base-image/BTCUSDT', // Opcional: URL de imagen
    // );
    context.read<PushNotificationBloc>().add(SendTestPushNotificationEvent());
  }
}
