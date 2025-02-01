import 'package:flutter/material.dart';

class TelegramNotificationSettings extends StatelessWidget {
  const TelegramNotificationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    bool isConfigured = true; // Example status

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Token de Telegram',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          TextField(
            decoration: InputDecoration(
              hintText: 'Ingrese el token de Telegram',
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
          const SizedBox(height: 20),
          Row(
            children: [
              ElevatedButton(
                onPressed: () {
                  // Acción para Telegram User
                },
                child: const Text('Telegram User'),
              ),
              const SizedBox(width: 20),
              ElevatedButton(
                onPressed: () {
                  // Acción para Telegram Group
                },
                child: const Text('Telegram Group'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
