import 'package:flutter/material.dart';
import 'create_alert_page.dart'; // Importar la nueva página de creación de alerta

class AlertsPage extends StatelessWidget {
  const AlertsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas'),
      ),
      body: ListView.builder(
        itemCount: 10, // Aquí puedes reemplazar con el número real de alertas
        itemBuilder: (context, index) {
          return ListTile(
            title: Text('Alerta ${index + 1}'),
            subtitle: Text('Descripción de la alerta ${index + 1}'),
            onTap: () {
              // Acción al tocar una alerta
            },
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
