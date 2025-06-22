import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/core/utils/number_format_utils.dart';
import 'package:tradevigil/core/utils/snackbar_helper.dart';
import 'package:tradevigil/features/alerts/domain/constants/active_alert_templates.dart';
import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';
import 'package:tradevigil/features/alerts/domain/models/alert.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/auth/presentation/pages/login_page.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_bloc.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_event.dart';
import 'package:tradevigil/shared/presentation/widgets/section_title.dart';
import 'package:tradevigil/shared/presentation/widgets/sort_dialog.dart';
import 'create_alert_page.dart';
import '../widgets/alert_list_item.dart';
import '../../domain/models/alert_details.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_event.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_state.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_event.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_state.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/material_symbols.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  final ScrollController _scrollController = ScrollController();
  late ActiveAlertsBloc _activeAlertsBloc;

  // Available fields for sorting
  final Map<String, String> _sortFields = {
    'createdAt': 'Creation date',
    'lastNotifiedAt': 'Last notification',
    'symbol': 'Symbol',
    'alertType': 'Alert type',
    'status': 'Status',
    // add more according to your backend
  };

  String _sortField = 'createdAt';
  SortDirection _sortDirection = SortDirection.desc;

  @override
  void initState() {
    super.initState();
    _activeAlertsBloc = BlocProvider.of<ActiveAlertsBloc>(context);
    _loadAlerts();
    _scrollController.addListener(_onScroll);
  }

  void _loadAlerts() {
    _activeAlertsBloc.add(LoadActiveAlerts(
      sortBy: _sortField,
      direction: _sortDirection == SortDirection.desc ? 'desc' : 'asc',
    ));
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      final state = _activeAlertsBloc.state;
      if (state is ActiveAlertsLoaded && !state.hasReachedMax) {
        _activeAlertsBloc.add(LoadMoreActiveAlerts(
          page: state.currentPage + 1,
          sortBy: _sortField,
          direction: _sortDirection == SortDirection.desc ? 'desc' : 'asc',
        ));
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    _loadAlerts();
  }

  // opens the sort modal
  void _openSortDialog() {
    showDialog(
      context: context,
      builder: (_) => SortDialog(
        initialField: _sortField,
        initialDirection: _sortDirection,
        fields: _sortFields,
        onApply: (field, direction) {
          setState(() {
            _sortField = field;
            _sortDirection = direction;
          });
          _loadAlerts();
        },
      ),
    );
  }

  String _fieldLabel(String f) => _sortFields[f] ?? f;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AlertsBloc, AlertsState>(
      listener: (context, state) {
        if (state is AlertDeleted) {
          // Show success message
          SnackbarHelper.showSuccessSnackbar('Alert deleted successfully');
          // Reload alert list
          _loadAlerts();
        } else if (state is AlertActiveStatusChanged) {
          // Show success message when changing status
          SnackbarHelper.showSuccessSnackbar(
            state.alert.active
                ? 'Alert activated successfully'
                : 'Alert deactivated successfully',
          );
          // Reload alert list
          _loadAlerts();
        }

        if (state is AlertCreated || state is AlertDeleted) {
          context.read<AlertLimitBloc>().add(CheckAlertLimitEvent());
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const SectionTitle(text: 'Active Alerts'),
          actions: [
            // Login if not authenticated
            BlocBuilder<AuthBloc, dynamic>(
              builder: (ctx, st) {
                if (st is Unauthenticated || st is AuthInitial) {
                  return TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                    ),
                    child: const Text('Login',
                        style: TextStyle(color: Colors.white70)),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // FILTER / SORT ROW
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.4),
                      border: Border.all(
                        color: const Color(0xFF18FFFF).withOpacity(0.6),
                        width: 1.2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Filter:',
                            style: TextStyle(color: Colors.white70)),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _openSortDialog,
                          child: Row(
                            children: [
                              Text(
                                _fieldLabel(_sortField),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _sortDirection == SortDirection.desc
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                size: 20,
                                color: const Color(0xFF18FFFF),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // LIST
            Expanded(
              child: BlocBuilder<ActiveAlertsBloc, ActiveAlertsState>(
                builder: (ctx, st) {
                  if (st is ActiveAlertsLoading) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF18FFFF)));
                  } else if (st is ActiveAlertsError) {
                    return Center(
                        child: Text(st.message,
                            style: const TextStyle(color: Colors.redAccent)));
                  } else if (st is ActiveAlertsLoaded) {
                    final alerts = st.alerts;

                    if (alerts.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.notifications_active_outlined,
                                size: 80,
                                color: Colors.white54,
                              ),
                              const SizedBox(height: 24),
                              const Text(
                                'No active alerts yet',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Create an alert to get notified about market changes.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 32),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          CreateAlertPage.builder(context),
                                    ),
                                  ).then((_) => _loadAlerts());
                                },
                                icon: Iconify(
                                  MaterialSymbols.alarm_add_outline_rounded,
                                  color: Colors.black,
                                  size: 24,
                                ),
                                label: const Text('Create New Alert'),
                                style: ElevatedButton.styleFrom(
                                  foregroundColor: Colors.black,
                                  backgroundColor: const Color(0xFF18FFFF),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: _onRefresh,
                      // color: const Color(0xFF18FFFF),
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: alerts.length + 1,
                        itemBuilder: (c, i) {
                          if (i >= alerts.length) {
                            return st.hasReachedMax
                                ? const SizedBox.shrink()
                                : const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Center(
                                        child: CircularProgressIndicator(
                                            color: Color(0xFF18FFFF))),
                                  );
                          }
                          final a = alerts[i];
                          final title = formatActiveCondition(
                            alertType: a.alertType.key,
                            condition: a.alertCondition?.key ?? 'default',
                            params: {
                              'symbol': a.symbol.replaceAll('-', ''),
                              'conditionValue':
                                  formatNumberHuman(a.conditionValue),
                              'changePercent':
                                  formatNumberHuman(a.conditionValue),
                              'period': formatNumberHuman(a.indicatorValue),
                              'volumeMultiplier': a.volumeMultiplier.toString(),
                              'bars': a.conditionValue2.toString(),
                              'interval': a.interval ?? '',
                            },
                          );
                          final details = AlertDetails(
                            symbol: a.symbol,
                            interval: a.interval ?? '',
                            type: a.alertType,
                            status: a.active
                                ? 'Active'
                                : a.notified
                                    ? 'Executed'
                                    : 'Inactive',
                            condition: title,
                            image: a.baseImageUrl,
                          );
                          return AlertListItem(
                            alertDetails: details,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CreateAlertPage.builder(context, alert: a),
                              ),
                            ),
                            onEdit: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CreateAlertPage.builder(context, alert: a),
                              ),
                            ),
                            onToggleActive: () {
                              context.read<AlertsBloc>().add(
                                    ChangeAlertActiveStatus(
                                      id: a.id!,
                                      active: !a.active,
                                    ),
                                  );
                            },
                            onDelete: () {
                              context
                                  .read<AlertsBloc>()
                                  .add(DeleteAlert(a.id!));
                            },
                            onDuplicate: () => _onAlertDuplicate(a),
                          );
                        },
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onAlertDuplicate(Alert alert) {
    final duplicatedAlert = alert.copyWith(
      id: null,
      createdAt: null,
      updatedAt: null,
      userCreated: null,
      userUpdated: null,
      notified: false,
      lastNotifiedAt: null,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateAlertPage.builder(
          context,
          alert: duplicatedAlert,
        ),
      ),
    );
  }
}
