import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alert_form_bloc/alert_form_bloc.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alerts_bloc/alerts_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/create_alert_general_tab.dart';
import '../widgets/create_alert_notifications_tab.dart';

class CreateAlertPage extends StatefulWidget {
  const CreateAlertPage({super.key});

  @override
  CreateAlertPageState createState() => CreateAlertPageState();

  static Widget builder(BuildContext context) {
    return BlocProvider<AlertFormBloc>(
      create: (context) => sl<AlertFormBloc>()..add(AlertInitialEvent()),
      child: const CreateAlertPage(),
    );
  }
}

class CreateAlertPageState extends State<CreateAlertPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int notificationCount = 0;
  // Obtener la lista filtrada de AlertConditionType
  

  // final GlobalKey<_CreateAlertGeneralTabState> generalTabKey = GlobalKey();
  // final GlobalKey<_CreateAlertNotificationsTabState> notificationsTabKey = GlobalKey();

  void updateNotificationCount(int count) {
    setState(() {
      notificationCount = count;
    });
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFF303030),
        appBar: AppBar(
          backgroundColor: const Color(0xFF303030),
          title: const Text(
            'Crear Alerta',
            style: TextStyle(color: Colors.white),
          ),
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
          bottom: TabBar(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            dividerHeight: 3.0,
            indicatorSize: TabBarIndicatorSize.values[1],
            controller: _tabController,
            tabs: [
              const Tab(text: 'General'),
              Tab(text: 'Notificaciones ($notificationCount)'),
            ],
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    CreateAlertGeneralTab(),
                    CreateAlertNotificationsTab(),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF44336),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF616161),
                        ),
                        child: const Text('Cancelar',
                            style: TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          // Extraer datos del formulario general
                          // final generalData =
                          // generalTabKey.currentState?.getAlertGeneralData();
                          // Extraer notificaciones seleccionadas
                          // final notifications = notificationsTabKey.currentState
                          // ?.getSelectedNotifications() ??
                          [];

                          final generalData = {
                            'alertType': AlertType.PRICE,
                            'brokerName': 'Binance',
                            'symbol': 'BTCUSDT',
                            'alertCondition': AlertConditionType.GREATER_THAN,
                          };

                          if (generalData != null) {
                            // Construir el objeto Alert (valores dummy para id, userId, createdAt, etc.)
                            final alert = Alert(
                              id: DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString(),
                              userId:
                                  'currentUser', // Reemplazar según convenga
                              alertType: generalData['alertType'] as AlertType,
                              notifications: [],
                              brokerName: generalData['brokerName'] as String?,
                              symbol: generalData['symbol'] as String,
                              alertCondition: generalData['alertCondition']
                                  as AlertConditionType,
                              indicatorValue: null,
                              conditionValue: null,
                              conditionValue2: null,
                              interval: null,
                              volumeMultiplier: null,
                              cooldown: null,
                              note: null,
                              createdAt: DateTime.now(),
                              updatedAt: DateTime.now(),
                              userCreated: null,
                              userUpdated: null,
                            );
                            // Ejecutar el evento de creación de alerta
                            // El uso del BlocProvider depende de la implementación actual
                            // Se asume:
                            // context.read<AlertsBloc>().add(CreateAlert(alert));
                            Navigator.of(context).pop();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF303030),
                        ),
                        child: const Text('Guardar',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
