import 'package:flutter/material.dart';

class EmailNotificationSettings extends StatelessWidget {
  const EmailNotificationSettings({super.key});

  @override
  Widget build(BuildContext context) {
    bool isConfigured = true; // Example status

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Email: user@example.com', style: TextStyle(fontSize: 18)),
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
