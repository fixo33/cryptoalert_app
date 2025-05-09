import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alert_form_bloc/alert_form_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_state.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/features/brokers/presentation/bloc/broker_select_options_cubit.dart';
import 'package:tradevigil/features/pairs/presentation/bloc/pair_select_options_cubit.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import '../widgets/create_alert_general_tab.dart';
import '../widgets/create_alert_notifications_tab.dart';
import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:tradevigil/core/utils/snackbar_helper.dart';

class CreateAlertPage extends StatefulWidget {
  final Alert? alert;
  const CreateAlertPage({super.key, this.alert});

  @override
  CreateAlertPageState createState() => CreateAlertPageState();

  static Widget builder(BuildContext context, {Alert? alert}) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<BrokerSelectOptionsCubit>(
          create: (context) => sl<BrokerSelectOptionsCubit>()..loadBrokers(),
        ),
        BlocProvider<PairSelectOptionsCubit>(
          create: (context) => sl<PairSelectOptionsCubit>()
            ..loadPairs('binance_Futures'), // o el broker por defecto
        ),
        BlocProvider<AlertFormBloc>(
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
        ),
      ],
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
    // context.read<BrokerSelectOptionsCubit>().loadBrokers();
    // context.read<PairSelectOptionsCubit>().loadPairs('');
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: MultiBlocListener(
        listeners: [
          BlocListener<AlertFormBloc, AlertFormState>(
            listener: (context, state) {
              if (state.errorMessage.isNotEmpty) {
                SnackbarHelper.showErrorSnackbar(state.errorMessage);
                context.read<AlertFormBloc>().add(ClearErrorMessageEvent());
              }
            },
          ),
          BlocListener<AlertsBloc, AlertsState>(
            listener: (context, state) {
              if (state is AlertSavingFailure) {
                SnackbarHelper.showErrorSnackbar(state.message);
              } else if (state is AlertCreated || state is AlertUpdated) {
                SnackbarHelper.showSuccessSnackbar(state is AlertCreated
                    ? 'Alerta creada exitosamente'
                    : 'Alerta actualizada exitosamente');
                NavigatorService.pushReplacementNamed(Routes.main);
              }
            },
          ),
        ],
        child: FuturisticBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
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
            body: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                  ),
                ),
                Padding(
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
                            child:
                                const Icon(Icons.delete, color: Colors.white),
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
                                  onPressed: state is AlertSavingLoading
                                      ? null
                                      : _onSave,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF303030),
                                  ),
                                  child: state is AlertSavingLoading
                                      ? const CircularProgressIndicator()
                                      : const Text('Guardar',
                                          style:
                                              TextStyle(color: Colors.white)),
                                );
                              }),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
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
    sl<AdInterstitialManager>().showIfAllowed(context, onAdClosed: () {
      // Acción a ejecutar después del anuncio, por ejemplo guardar la alerta.
      // Emitir el evento para guardar y crear alerta
      context.read<AlertFormBloc>().add(SaveAlertFormEvent());
    });
  }

  _onDelete() {
    // Emitir el evento para eliminar la alerta
    context.read<AlertFormBloc>().add(DeleteAlertEvent());
  }
}
