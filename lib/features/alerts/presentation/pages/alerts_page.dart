import 'package:crypto_alert/features/alerts/domain/constants/active_alert_templates.dart';
import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:crypto_alert/features/auth/presentation/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'create_alert_page.dart'; // Importar la nueva página de creación de alerta
import '../widgets/alert_list_item.dart'; // Import the new widget
import '../../domain/models/alert_details.dart'; // Import the new AlertDetails class
import 'package:crypto_alert/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_bloc.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_event.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_state.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});
  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  final ScrollController _scrollController = ScrollController();
  late ActiveAlertsBloc _activeAlertsBloc;

  @override
  void initState() {
    super.initState();
    _activeAlertsBloc = BlocProvider.of<ActiveAlertsBloc>(context);
    _activeAlertsBloc.add(LoadActiveAlerts());
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100) {
        final state = _activeAlertsBloc.state;
        if (state is ActiveAlertsLoaded && !state.hasReachedMax) {
          _activeAlertsBloc
              .add(LoadMoreActiveAlerts(page: state.currentPage + 1));
        }
      }
    });
  }

  Future<void> _onRefresh() async {
    _activeAlertsBloc.add(RefreshActiveAlerts());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alertas Activas'),
        actions: <Widget>[
          BlocBuilder<AuthBloc, dynamic>(
            builder: (context, state) {
              return ((state is Unauthenticated) || (state is AuthInitial))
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
            },
          ),
        ],
      ),
      body: BlocBuilder<ActiveAlertsBloc, ActiveAlertsState>(
        builder: (context, state) {
          if (state is ActiveAlertsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ActiveAlertsError) {
            return Center(child: Text(state.message));
          } else if (state is ActiveAlertsLoaded) {
            final alerts = state.alerts;
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: ListView.builder(
                controller: _scrollController,
                itemCount: alerts.length + 1,
                itemBuilder: (context, index) {
                  if (index >= alerts.length) {
                    return state.hasReachedMax
                        ? const SizedBox.shrink()
                        : const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Center(child: CircularProgressIndicator()),
                          );
                  }
                  final alert = alerts[index];
                  // Ejemplo de valores de parámetros, se deben reemplazar según tu lógica
                  final formattedTitle = formatActiveCondition(
                    alertType: alert.alertType.key,
                    condition: alert.alertCondition?.key ?? 'default',
                    params: {
                      'symbol': alert.symbol,
                      'conditionValue': alert.conditionValue
                          .toString(), // Reemplaza por el valor real
                      'changePercent': alert.conditionValue
                          .toString(), // Agrega otros parámetros según la plantilla (p.ej., 'changePercent', 'period', etc.)
                      'period': alert.indicatorValue
                          .toString(), // Agrega otros parámetros según la plantilla (p.ej., 'changePercent', 'period', etc.)
                      'volumeMultiplier': alert.volumeMultiplier.toString(),
                      // Agrega otros parámetros según la plantilla (p.ej., 'changePercent', 'period', etc.)
                      'bars': alert.conditionValue2
                          .toString(), // Reemplaza por el valor real
                    },
                  );
                  final alertDetails = AlertDetails(
                    symbol: alert.symbol,
                    interval: alert.interval ?? '',
                    type: alert.alertType,
                    status: 'Active',
                    condition: formattedTitle,
                    image: alert.baseImageUrl,
                  );
                  return AlertListItem(
                    title: alertDetails.symbol,
                    description: 'Detalle de alerta',
                    alertDetails: alertDetails,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CreateAlertPage.builder(context, alert: alert),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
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
