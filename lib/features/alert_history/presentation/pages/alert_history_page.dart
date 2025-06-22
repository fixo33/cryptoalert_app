import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_bloc.dart';
import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_event.dart';
import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_state.dart';
import 'package:tradevigil/features/alert_history/presentation/widgets/alert_history_list_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/shared/presentation/widgets/section_title.dart';
import 'package:tradevigil/shared/presentation/widgets/sort_dialog.dart';
import 'dart:ui';

class AlertHistoryPage extends StatefulWidget {
  const AlertHistoryPage({super.key});

  @override
  State<AlertHistoryPage> createState() => _AlertHistoryPageState();
}

class _AlertHistoryPageState extends State<AlertHistoryPage> {
  final ScrollController _scrollController = ScrollController();
  late AlertHistoryBloc _alerthistoryBloc;

  // Campos disponibles para ordenar según tu esquema
  final Map<String, String> _sortFields = {
    'executedAt': 'Execution date',
    'evaluatedValue': 'Evaluated value',
    'status': 'Status',
    'notifiedChannels': 'Channels',
    // add more if your backend supports it
  };

  String _sortField = 'executedAt';
  SortDirection _sortDirection = SortDirection.desc;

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
          _alerthistoryBloc.add(FetchAlertHistory(
            sortBy: _sortField,
            direction: _sortDirection == SortDirection.desc ? 'desc' : 'asc',
          ));
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _alerthistoryBloc = BlocProvider.of<AlertHistoryBloc>(context);
    _onLoadHistory();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      final state = _alerthistoryBloc.state;
      if (state is AlertHistoryLoaded && !state.hasReachedMax) {
        _alerthistoryBloc.add(
          LoadMoreAlertHistory(
            page: state.currentPage + 1,
            sortBy: _sortField,
            direction: _sortDirection == SortDirection.desc ? 'desc' : 'asc',
          ),
        );
      }
    }
  }

  Future<void> _onLoadHistory() async {
    _alerthistoryBloc.add(FetchAlertHistory(
      sortBy: _sortField,
      direction: _sortDirection == SortDirection.desc ? 'desc' : 'asc',
    ));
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
          text: 'Alert History',
        ),
      ),
      body: Column(
        children: [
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
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onLoadHistory,
              child: BlocBuilder<AlertHistoryBloc, AlertHistoryState>(
                builder: (context, state) {
                  if (state is AlertHistoryLoading ||
                      state is AlertHistoryInitial) {
                    return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF18FFFF)));
                  } else if (state is AlertHistoryLoaded) {
                    final alerts = state.alerts;

                    if (alerts.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 32.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.history_toggle_off_outlined,
                                size: 80,
                                color: Colors.white54,
                              ),
                              SizedBox(height: 24),
                              Text(
                                'No alert history yet',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Triggered alerts will be shown here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: alerts.length + 1,
                      itemBuilder: (context, index) {
                        if (index >= alerts.length) {
                          return state.hasReachedMax
                              ? const SizedBox.shrink()
                              : const Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Center(
                                      child: CircularProgressIndicator(
                                          color: Color(0xFF18FFFF))),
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
          ),
        ],
      ),
    );
  }

  String _fieldLabel(String f) => _sortFields[f] ?? f;
}
