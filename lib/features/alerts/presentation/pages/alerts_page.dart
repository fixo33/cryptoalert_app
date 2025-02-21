import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:crypto_alert/features/auth/presentation/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'create_alert_page.dart'; // Importar la nueva página de creación de alerta
import '../widgets/alert_list_item.dart'; // Import the new widget
import '../../domain/models/alert_details.dart'; // Import the new AlertDetails class

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> alertExamples = [
      {
        'title': 'Alerta de Precio',
        'description': 'BTCUSD > \$50,000',
        'alertDetails': AlertDetails(
            symbol: 'BTCUSD',
            interval: '1h',
            type: 'Price',
            status: 'Active',
            condition: '> \$50,000',
            image:
                'https://www.criptonoticias.com/wp-content/uploads/2023/10/BC_Logo_.png' // New image parameter
            ),
        'alert': Alert(
          id: '1',
          userId: 'currentUser',
          alertType: AlertType.PRICE,
          notifications: [NotificationType.PUSH],
          brokerName: 'Binance',
          symbol: 'BTCUSD',
          alertCondition:
              AlertConditionType.CROSS_UP, // Reemplazar según definición
          indicatorValue: 0,
          conditionValue: 50000,
          conditionValue2: 0,
          interval: '1h',
          volumeMultiplier: '5x',
          cooldown: null,
          note: null,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          userCreated: null,
          userUpdated: null,
        ),
      },
      {
        'title': 'Alerta de Porcentaje',
        'description': 'ETHUSD sube 5% en 1h',
        'alertDetails': AlertDetails(
            symbol: 'ETHUSD',
            interval: '1h',
            type: 'Percentage',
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
            type: 'Volume',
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
            type: 'RSI',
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
            type: 'EMA',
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
          BlocBuilder<AuthBloc, AuthState>(builder: (context, state) {
            print('AuthState: $state');
            return state is Unauthenticated || state is AuthInitial
                ? TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginPage()),
                      );
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : Colors.grey,
                      ),
                    ),
                  )
                : Container();
          }),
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CreateAlertPage.builder(
                    context,
                    alert: alertExamples[index]['alert'] as Alert,
                  ),
                ),
              );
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
              return CreateAlertPage.builder(context);
            },
          );
        },
        tooltip: 'Añadir alerta',
        child: const Icon(Icons.alarm_add),
      ),
    );
  }
}
