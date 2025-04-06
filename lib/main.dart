import 'package:crypto_alert/core/service/firebase_service.dart';
import 'package:crypto_alert/core/di/injector.dart';
import 'package:crypto_alert/core/routes/app_routes.dart';
import 'package:crypto_alert/core/theme/app_theme.dart';
import 'package:crypto_alert/core/utils/navigator_service.dart';
import 'package:crypto_alert/core/utils/notification_helper.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/history_alerts_bloc/history_alerts_bloc.dart';
import 'package:crypto_alert/features/auth/domain/usecases/login_usecase.dart';
import 'package:crypto_alert/features/auth/domain/usecases/register_usecase.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/login_bloc.dart';
import 'package:crypto_alert/features/auth/presentation/bloc/blocs/signup_bloc.dart';
import 'package:crypto_alert/features/alerts/presentation/pages/history_alert_page.dart';
import 'package:crypto_alert/features/settings/presentation/bloc/email_notification/email_notification_bloc.dart';
import 'package:crypto_alert/features/landing/presentation/pages/landing_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:crypto_alert/features/alerts/presentation/pages/alerts_page.dart';
import 'package:crypto_alert/features/settings/presentation/pages/settings_page.dart';
import 'package:crypto_alert/features/menu/presentation/pages/menu_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:crypto_alert/features/alerts/domain/usecases/get_user_active_alerts_paginated_usecase.dart';
import 'package:crypto_alert/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  await Firebase.initializeApp();

  // Inicializar NotificationHelper junto con Firebase
  await sl<NotificationHelper>().init();
  await sl<FirebaseService>().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => sl<AuthBloc>()..add(AuthCheckRequested()),
        ),
        BlocProvider<LoginBloc>(
          create: (context) => LoginBloc(loginUseCase: sl<LoginUseCase>()),
        ),
        BlocProvider<SignupBloc>(
          create: (context) =>
              SignupBloc(registerUseCase: sl<RegisterUseCase>()),
        ),
        BlocProvider<AlertsBloc>(
          create: (context) => sl<AlertsBloc>(),
        ),
        BlocProvider<ActiveAlertsBloc>(
          create: (context) => ActiveAlertsBloc(
            getUserActiveAlertsPaginatedUseCase:
                sl<GetUserActiveAlertsPaginatedUseCase>(),
          ),
        ),
        BlocProvider<HistoryAlertsBloc>(
          create: (context) => HistoryAlertsBloc(
            getUserHistoryAlertsPaginatedUseCase: sl(),
          ),
        ),
        BlocProvider<EmailNotificationBloc>(
          create: (context) => EmailNotificationBloc(
              getSessionUseCase: sl(), sendTestEmailUseCase: sl()),
        ),
      ],
      child: MaterialApp(
        title: 'Crypto Alert',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        debugShowCheckedModeBanner: false,
        navigatorKey: NavigatorService.navigatorKey,
        initialRoute: Routes.main,
        onGenerateRoute: Routes.generateRoute,
      ),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();

  static Widget builder(BuildContext context) {
    return const MainPage();
  }
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Verificar si el usuario está autenticado
    final authState = context.watch<AuthBloc>().state;
    final bool isAuthenticated = authState is Authenticated;

    // Si no está autenticado, mostrar la landing page
    if (!isAuthenticated) {
      return const LandingPage();
    }

    // Si está autenticado, mostrar la app normal con navegación
    const List<Widget> pages = <Widget>[
      AlertsPage(),
      HistoryAlertPage(),
      SettingsPage(),
      MenuPage(),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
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
        selectedFontSize: 13,
        unselectedFontSize: 13,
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

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
}
