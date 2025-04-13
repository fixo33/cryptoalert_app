import 'dart:ui'; // Para el uso de BackdropFilter
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/features/alerts/domain/constants/active_alert_templates.dart';
import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/auth/presentation/pages/login_page.dart';
import 'create_alert_page.dart';
import '../widgets/alert_list_item.dart';
import '../../domain/models/alert_details.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_event.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_state.dart';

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
      backgroundColor: Colors.transparent,
      // Utilizamos un AppBar semi-transparente con texto estilizado
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Alertas Activas',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            shadows: const [
              Shadow(
                blurRadius: 4.0,
                color: Colors.blueAccent,
                offset: Offset(1.0, 1.0),
              ),
            ],
          ),
        ),
        actions: <Widget>[
          BlocBuilder<AuthBloc, dynamic>(
            builder: (context, state) {
              if (state is Unauthenticated || state is AuthInitial) {
                return TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LoginPage()),
                    );
                  },
                  child: const Text(
                    'Login',
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      // Fondo con gradiente futurista
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F0C29),
              Color(0xFF302B63),
              Color(0xFF24243E),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: BlocBuilder<ActiveAlertsBloc, ActiveAlertsState>(
          builder: (context, state) {
            if (state is ActiveAlertsLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ActiveAlertsError) {
              return Center(
                  child: Text(state.message,
                      style: const TextStyle(color: Colors.white)));
            } else if (state is ActiveAlertsLoaded) {
              final alerts = state.alerts;
              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(bottom: 80.0),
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
                    // Se formatea el título de la alerta usando la plantilla correspondiente
                    final formattedTitle = formatActiveCondition(
                      alertType: alert.alertType.key,
                      condition: alert.alertCondition?.key ?? 'default',
                      params: {
                        'symbol': alert.symbol,
                        'conditionValue': alert.conditionValue.toString(),
                        'changePercent': alert.conditionValue.toString(),
                        'period': alert.indicatorValue.toString(),
                        'volumeMultiplier': alert.volumeMultiplier.toString(),
                        'bars': alert.conditionValue2.toString(),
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
      ),
      // FloatingActionButton estilizado para agregar nuevas alertas
      // floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      // floatingActionButton: FloatingActionButton(
      //   backgroundColor: Colors.cyanAccent.withOpacity(0.8),
      //   onPressed: () {
      //     showModalBottomSheet(
      //       context: context,
      //       isScrollControlled: true,
      //       useSafeArea: true,
      //       backgroundColor: Colors.transparent,
      //       builder: (BuildContext context) {
      //         return CreateAlertPage.builder(context);
      //       },
      //     );
      //   },
      //   tooltip: 'Añadir alerta',
      //   child: const Icon(Icons.alarm_add, color: Colors.white),
      // ),
    );
  }
}
