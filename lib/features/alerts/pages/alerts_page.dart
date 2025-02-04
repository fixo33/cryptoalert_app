import 'package:crypto_alert/core/widgets/custom_alert_dialogs.dart';
import 'package:crypto_alert/features/login/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'create_alert_page.dart'; // Importar la nueva página de creación de alerta
import '../widgets/alert_list_item.dart'; // Import the new widget
import '../models/alert_details.dart'; // Import the new AlertDetails class

class AlertsPage extends StatelessWidget {
  const AlertsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> alertExamples = [
      {
        'title': 'Alerta de Precio',
        'description': 'BTCUSD > \$50,000',
        'alertDetails': AlertDetails(
            symbol: 'BTCUSD',
            interval: '1h',
            type: 'Price Alert',
            status: 'Active',
            condition: '> \$50,000',
            image:
                'https://www.criptonoticias.com/wp-content/uploads/2023/10/BC_Logo_.png' // New image parameter
            )
      },
      {
        'title': 'Alerta de Porcentaje',
        'description': 'ETHUSD sube 5% en 1h',
        'alertDetails': AlertDetails(
            symbol: 'ETHUSD',
            interval: '1h',
            type: 'Percentage Alert',
            status: 'Active',
            condition: 'sube 5%',
            image:
                'https://www.criptonoticias.com/wp-content/uploads/2023/10/BC_Logo_.png' // New image parameter
            )
      },
      {
        'title': 'Alerta de Volumen',
        'description': 'BTCUSD volumen 10x',
        'alertDetails': AlertDetails(
            symbol: 'BTCUSD',
            interval: '1h',
            type: 'Volume Alert',
            status: 'Active',
            condition: 'volumen 10x',
            image:
                'https://www.criptonoticias.com/wp-content/uploads/2023/10/BC_Logo_.png' // New image parameter
            )
      },
      {
        'title': 'Alerta de RSI',
        'description': 'RSI de BTCUSD > 70',
        'alertDetails': AlertDetails(
            symbol: 'BTCUSD',
            interval: '1h',
            type: 'RSI Alert',
            status: 'Active',
            condition: '> 70',
            image:
                'https://www.criptonoticias.com/wp-content/uploads/2023/10/BC_Logo_.png' // New image parameter
            )
      },
      {
        'title': 'Alerta de EMA',
        'description': 'EMA de ETHUSD cruza hacia arriba',
        'alertDetails': AlertDetails(
            symbol: 'ETHUSD',
            interval: '1h',
            type: 'EMA Alert',
            status: 'Active',
            condition: 'cruza hacia arriba',
            image:
                'https://w7.pngwing.com/pngs/268/1013/png-transparent-ethereum-eth-hd-logo.png' // New image parameter
            )
      },
      // ...agregar más ejemplos según las combinaciones de creación de alertas
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
            child: const Text(
              'Login',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: alertExamples.length,
        itemBuilder: (context, index) {
          return AlertListItem(
            title: alertExamples[index]['title']!,
            description: alertExamples[index]['description']!,
            alertDetails: alertExamples[index]['alertDetails']
                as AlertDetails, // Pass the AlertDetails object
            onTap: () {
              CustomAlertDialogs.showInfoDialog(
                  context, alertExamples[index]['title']!, null);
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
