/* 
import 'package:tradevigil/features/alert_history/presentation/widgets/history_list_item.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/history_alerts_bloc/history_alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/history_alerts_bloc/history_alerts_event.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/history_alerts_bloc/history_alerts_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HistoryAlertPage extends StatefulWidget {
  const HistoryAlertPage({super.key});

  @override
  State<HistoryAlertPage> createState() => _HistoryAlertPageState();
}

class _HistoryAlertPageState extends State<HistoryAlertPage> {
  final ScrollController _scrollController = ScrollController();
  late HistoryAlertsBloc _historyAlertsBloc;

  @override
  void initState() {
    super.initState();
    _historyAlertsBloc = BlocProvider.of<HistoryAlertsBloc>(context);
    _historyAlertsBloc.add(LoadHistoryAlerts());
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.atEdge &&
        _scrollController.position.pixels != 0) {
      final state = _historyAlertsBloc.state;
      if (state is HistoryAlertsLoaded && !state.hasReachedMax) {
        _historyAlertsBloc.add(
          LoadMoreHistoryAlerts(page: state.currentPage + 1),
        );
      }
    }
  }

  Future<void> _onRefresh() async {
    _historyAlertsBloc.add(RefreshHistoryAlerts());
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
        title: const Text('Historial de Alertas'),
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: BlocBuilder<HistoryAlertsBloc, HistoryAlertsState>(
          builder: (context, state) {
            if (state is HistoryAlertsLoading ||
                state is HistoryAlertsInitial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is HistoryAlertsLoaded) {
              final alerts = state.alerts;
              return ListView.builder(
                controller: _scrollController,
                itemCount: alerts.length,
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
                  return HistoryListItem(
                      title: alert.symbol,
                      onTap: () {},
                      alertHistory: alert);
                },
              );
            } else if (state is HistoryAlertsError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
*/
