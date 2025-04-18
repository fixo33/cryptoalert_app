import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_bloc.dart';
import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_event.dart';
import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_state.dart';
import 'package:tradevigil/features/alert_history/presentation/widgets/alert_history_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/shared/presentation/widgets/section_title.dart';

class AlertHistoryPage extends StatefulWidget {
  const AlertHistoryPage({super.key});

  @override
  State<AlertHistoryPage> createState() => _AlertHistoryPageState();
}

class _AlertHistoryPageState extends State<AlertHistoryPage> {
  final ScrollController _scrollController = ScrollController();
  late AlertHistoryBloc _alerthistoryBloc;

  @override
  void initState() {
    super.initState();
    _alerthistoryBloc = BlocProvider.of<AlertHistoryBloc>(context);
    _alerthistoryBloc.add(FetchAlertHistory());
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.atEdge &&
        _scrollController.position.pixels != 0) {
      final state = _alerthistoryBloc.state;
      if (state is AlertHistoryLoaded && !state.hasReachedMax) {
        _alerthistoryBloc.add(
          LoadMoreAlertHistory(page: state.currentPage + 1),
        );
      }
    }
  }

  Future<void> _onRefresh() async {
    _alerthistoryBloc.add(RefreshAlertHistory());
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const SectionTitle(
          text: 'Alertas Activas',
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: BlocBuilder<AlertHistoryBloc, AlertHistoryState>(
          builder: (context, state) {
            if (state is AlertHistoryLoading || state is AlertHistoryInitial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is AlertHistoryLoaded) {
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
                  return AlertHistoryListItem(
                      title: alert.alert.symbol,
                      onTap: () {},
                      alertHistory: alert);
                },
              );
            } else if (state is AlertHistoryError) {
              return Center(child: Text(state.message));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
