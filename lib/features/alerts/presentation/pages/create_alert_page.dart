import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/routes/app_routes.dart';
import 'package:crypto_alert/core/utils/navigator_service.dart';
import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alert_form_bloc/alert_form_bloc.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alerts_bloc/alerts_state.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/create_alert_general_tab.dart';
import '../widgets/create_alert_notifications_tab.dart';
import 'package:crypto_alert/features/alerts/domain/models/alert.dart';

class CreateAlertPage extends StatefulWidget {
  final Alert? alert;
  const CreateAlertPage({super.key, this.alert});

  @override
  CreateAlertPageState createState() => CreateAlertPageState();

  static Widget builder(BuildContext context, {Alert? alert}) {
    return BlocProvider<AlertFormBloc>(
      create: (context) {
        final bloc = sl<AlertFormBloc>();
        if (bloc.state is AlertFormInitial) {
          bloc.add(AlertInitialEvent());
        }
        // Si se pasa alerta, cargar datos para editar
        if (alert != null) {
          bloc.add(LoadAlertToEditEvent(alert: alert));
        }
        return bloc;
      },
      child: CreateAlertPage(alert: alert),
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
      child: BlocListener<AlertFormBloc, AlertFormState>(
        listener: (context, state) {
          if (state.errorMessage?.isNotEmpty ?? false) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.all(16),
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: 'Cerrar',
                  textColor: Colors.white,
                  onPressed: () {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  },
                ),
              ),
            );
            // Limpiar el mensaje de error
            context.read<AlertFormBloc>().add(ClearErrorMessageEvent());
          }
        },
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
                BlocSelector<AlertFormBloc, AlertFormState,
                        List<NotificationType>>(
                    selector: (state) => state.selectedNotifications,
                    builder: (context, notifications) {
                      return Tab(
                          text: 'Notificaciones (${notifications.length})');
                    }),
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
                        BlocBuilder<AlertsBloc, AlertsState>(
                            builder: (context, state) {
                          return ElevatedButton(
                            onPressed:
                                state is AlertSavingLoading ? null : _onSave,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF303030),
                            ),
                            child: state is AlertSavingLoading
                                ? const CircularProgressIndicator()
                                : const Text('Guardar',
                                    style: TextStyle(color: Colors.white)),
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _onSave() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Unauthenticated) {
      NavigatorService.pushNamed(Routes.login);
      return;
    }
    // Emitir el evento para guardar y crear alerta
    context.read<AlertFormBloc>().add(SaveAlertFormEvent());
  }

  _onDelete() {
    // Emitir el evento para eliminar la alerta
    context.read<AlertFormBloc>().add(DeleteAlertEvent());
  }
}
