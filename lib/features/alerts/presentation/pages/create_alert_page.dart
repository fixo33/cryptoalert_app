import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alert_form_bloc/alert_form_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_event.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_state.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/features/brokers/presentation/bloc/broker_select_options_cubit.dart';
import 'package:tradevigil/features/pairs/presentation/bloc/pair_select_options_cubit.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import '../widgets/create_alert_general_tab.dart';
import '../widgets/create_alert_notifications_tab.dart';
import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:tradevigil/core/utils/snackbar_helper.dart';
import 'dart:ui';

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
            ..loadPairs('binance_Spot'), // o el broker por defecto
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
      child: MultiBlocListener(
        listeners: [
          BlocListener<AlertFormBloc, AlertFormState>(
            listenWhen: (previous, current) =>
                previous.errorMessage != current.errorMessage &&
                current.errorMessage.isNotEmpty,
            listener: (context, state) {
              if (state.errorMessage.isNotEmpty) {
                SnackbarHelper.showErrorSnackbar(state.errorMessage);
                context.read<AlertFormBloc>().add(ClearErrorMessageEvent());
              }
            },
          ),
          BlocListener<AlertsBloc, AlertsState>(
            listenWhen: (previous, current) =>
                current is AlertSavingFailure ||
                current is AlertCreated ||
                current is AlertUpdated,
            listener: (context, state) {
              if (state is AlertSavingFailure) {
                SnackbarHelper.showErrorSnackbar(state.message);
              } else if (state is AlertCreated || state is AlertUpdated) {
                SnackbarHelper.showSuccessSnackbar(state is AlertCreated
                    ? 'Alert created successfully'
                    : 'Alert updated successfully');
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
              title: Text(
                widget.alert != null ? 'Edit Alert' : 'Create Alert',
                style: const TextStyle(color: Colors.white),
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
                labelColor:
                    AppColors.cyanFocus, // Color del texto de la pestaña activa
                unselectedLabelColor:
                    Colors.grey, // Color del texto de la pestaña inactiva
                indicatorColor: AppColors.cyanFocus, // Color del indicador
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                  'Notifications'), // Eliminado el estilo fijo
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.cyanOverlay,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${notifications.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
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
                          if (widget.alert != null)
                            ElevatedButton(
                              onPressed: _showDeleteConfirmationDialog,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF44336),
                              ),
                              child:
                                  const Icon(Icons.delete, color: Colors.white),
                            ),
                          if (widget.alert == null) const SizedBox.shrink(),
                          Row(
                            children: [
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF616161),
                                ),
                                child: const Text('Cancel',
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
                                      : const Text('Save',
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

  Future<void> _showDeleteConfirmationDialog() async {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: AlertDialog(
            backgroundColor: Colors.black87,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Colors.red.shade900,
                width: 1,
              ),
            ),
            title: const Text(
              'Delete alert?',
              style: TextStyle(color: Colors.white),
            ),
            content: const Text(
              'Are you sure you want to delete this alert? This action cannot be undone.',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              TextButton(
                onPressed: () {
                  _onDelete();
                  NavigatorService.popAndPushNamed(Routes.alerts);
                },
                style: TextButton.styleFrom(
                  backgroundColor: Colors.red.shade900.withOpacity(0.3),
                ),
                child: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  _onSave() {
    final authState = context.read<AuthBloc>().state;
    if (authState is Unauthenticated) {
      NavigatorService.pushNamed(Routes.login);
      return;
    }
    sl<AdInterstitialManager>().showIfAllowed(context, onAdClosed: () {
      context.read<AlertFormBloc>().add(SaveAlertFormEvent());
    });
  }

  _onDelete() {
    // context.read<AlertFormBloc>().add(DeleteAlertEvent());
    if (widget.alert == null || widget.alert!.id == null) return;
    context.read<AlertsBloc>().add(DeleteAlert(widget.alert!.id!));
  }
}
