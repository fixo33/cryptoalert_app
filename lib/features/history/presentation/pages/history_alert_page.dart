import 'package:flutter/material.dart';
// TODO: Update the import path below to the correct location of history_list_item.dart
// Example: import '../../widgets/history_list_item.dart';
// import '../../../alerts/presentation/widgets/history_list_item.dart';
import 'package:tradevigil/core/utils/snackbar_helper.dart';

class HistoryAlertPage extends StatefulWidget {
  const HistoryAlertPage({super.key});

  @override
  State<HistoryAlertPage> createState() => _HistoryAlertPageState();
}

class _HistoryAlertPageState extends State<HistoryAlertPage> {
  final ScrollController _scrollController = ScrollController();
  // Lista simulada de alertas históricas
  List<String> historyAlerts =
      List.generate(20, (index) => 'Alerta histórica ${index + 1}');

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      historyAlerts =
          List.generate(20, (index) => 'Alerta histórica ${index + 1}');
    });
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
        child: ListView.builder(
          controller: _scrollController,
          itemCount: historyAlerts.length,
          itemBuilder: (context, index) {
            final alert = historyAlerts[index];
            // return HistoryListItem(
            //   title: alert,
            //   onTap: () {
            //     SnackbarHelper.showSimpleSnackbar('Seleccionaste: $alert');
            //   },
            // );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            historyAlerts.add('Alerta histórica nueva');
          });
        },
        tooltip: 'Añadir alerta histórica',
        child: const Icon(Icons.add),
      ),
    );
  }
}
