import 'package:flutter/material.dart';
import 'create_alert_page.dart'; // Importar la nueva página de creación de alerta

class AlertsPage extends StatelessWidget {
  const AlertsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> alertExamples = [
      {'title': 'Alerta de Precio', 'description': 'BTCUSD > \$50,000'},
      {'title': 'Alerta de Porcentaje', 'description': 'ETHUSD sube 5% en 1h'},
      {'title': 'Alerta de Volumen', 'description': 'BTCUSD volumen 10x'},
      {'title': 'Alerta de RSI', 'description': 'RSI de BTCUSD > 70'},
      {
        'title': 'Alerta de EMA',
        'description': 'EMA de ETHUSD cruza hacia arriba'
      },
      // ...agregar más ejemplos según las combinaciones de creación de alertas
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas'),
      ),
      body: ListView.builder(
        itemCount: alertExamples.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: ListTile(
              title: Text(alertExamples[index]['title']!,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(alertExamples[index]['description']!),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Acción al tocar una alerta
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (BuildContext context) {
              return CreateAlertPage();
            },
          );
        },
        tooltip: 'Añadir alerta',
        child: const Icon(Icons.alarm_add),
      ),
    );
  }
}
