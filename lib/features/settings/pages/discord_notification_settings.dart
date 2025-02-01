import 'package:flutter/material.dart';

class DiscordNotificationSettings extends StatelessWidget {
  const DiscordNotificationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    bool isConfigured = false; // Example status

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Webhook URL de Discord',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextField(
            decoration: InputDecoration(
              hintText: 'Ingrese la URL del Webhook de Discord',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              ElevatedButton(
                onPressed: () {
                  // Acción para probar notificación
                },
                child: const Text('Probar Notificación'),
              ),
              const SizedBox(width: 20),
              Text(
                isConfigured ? 'Verificado' : 'No Configurado',
                style: TextStyle(
                  color: isConfigured ? Colors.green : Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
