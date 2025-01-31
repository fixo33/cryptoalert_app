import 'package:crypto_alert/core/styles/styles.dart';
import 'package:crypto_alert/core/widgets/custom_dropdown_button_form_field.dart';
import 'package:crypto_alert/core/enums/alert_enums.dart';
import 'package:crypto_alert/core/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'create_alert_general_tab.dart';
import 'create_alert_notifications_tab.dart';

class CreateAlertPage extends StatefulWidget {
  CreateAlertPage({super.key});

  @override
  CreateAlertPageState createState() => CreateAlertPageState();
}

class CreateAlertPageState extends State<CreateAlertPage>
    with SingleTickerProviderStateMixin {
  AlertType? selectedCondition = AlertType.PRICE;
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
              Tab(text: 'Notificaciones ($notificationCount)'),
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
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF303030),
                        ),
                        child: const Text('Guardar',
                            style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
