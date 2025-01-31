import 'package:crypto_alert/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:crypto_alert/features/alerts/pages/alerts_page.dart';
import 'package:crypto_alert/features/settings/pages/settings_page.dart'; // Importar la nueva página de configuración
import 'package:crypto_alert/features/settings/pages/account_settings_page.dart';
import 'package:crypto_alert/features/settings/pages/general_settings_page.dart';
import 'package:crypto_alert/features/settings/pages/notification_settings_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();
  // await FirebaseApi().initNotifications();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Crypto Alert',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      home: const MainPage(), // Cambiar la página inicial a MainPage
      routes: {
        '/alerts': (context) => const AlertsPage(),
        '/settings': (context) => const SettingsPage(), // Añadir ruta para SettingsPage
        '/account_settings': (context) => const AccountSettingsPage(),
        '/general_settings': (context) => const GeneralSettingsPage(),
        '/notification_settings': (context) => const NotificationSettingsPage(),
      },
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    AlertsPage(),
    SettingsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Alertas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Configuración',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}
