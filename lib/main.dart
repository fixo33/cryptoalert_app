import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/theme/app_theme.dart';
import 'package:crypto_alert/features/history/pages/history_alert_page.dart';
import 'package:crypto_alert/features/login/pages/login_page.dart';
import 'package:flutter/material.dart';
import 'package:crypto_alert/features/alerts/pages/alerts_page.dart';
import 'package:crypto_alert/features/settings/pages/settings_page.dart'; // Importar la nueva página de configuración
import 'package:crypto_alert/features/settings/pages/account_settings_page.dart';
import 'package:crypto_alert/features/settings/pages/general_settings_page.dart';
import 'package:crypto_alert/features/settings/pages/notification_settings_page.dart';
import 'package:crypto_alert/features/menu/pages/menu_page.dart'; // Importar la nueva página de menú

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();
  // await FirebaseApi().initNotifications();
  setupDependencies();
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
        '/settings': (context) =>
            const SettingsPage(), // Añadir ruta para SettingsPage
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
    HistoryAlertPage(),
    SettingsPage(),
    MenuPage(), // Añadir la nueva página de menú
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
        type: BottomNavigationBarType.fixed,
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Alertas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Historial',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Ajustes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu),
            label: 'Menú',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,

        selectedFontSize:
            13, // Ajusta el tamaño de la fuente para el elemento seleccionado
        unselectedFontSize:
            13, // Ajusta el tamaño de la fuente para los elementos no seleccionados
        selectedItemColor: Colors.amber,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,

        selectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.normal, color: Colors.amber),
        unselectedLabelStyle:
            const TextStyle(fontWeight: FontWeight.normal, color: Colors.grey),
      ),
    );
  }
}
