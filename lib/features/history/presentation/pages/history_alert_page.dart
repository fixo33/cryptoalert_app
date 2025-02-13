import 'package:flutter/material.dart';

class HistoryAlertPage extends StatelessWidget {
  const HistoryAlertPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alert History'),
      ),
      body: const Center(
        child: Text('History of alerts will be shown here.'),
      ),
    );
  }
}
