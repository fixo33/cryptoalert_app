import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/material_symbols.dart';
import 'package:tradevigil/core/service/firebase_service.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/theme/app_theme.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/core/utils/notification_helper.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/history_alerts_bloc/history_alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/pages/create_alert_page.dart';
import 'package:tradevigil/features/auth/domain/usecases/login_usecase.dart';
import 'package:tradevigil/features/auth/domain/usecases/register_usecase.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/login_bloc.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/signup_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/pages/history_alert_page.dart';
import 'package:tradevigil/features/settings/presentation/bloc/email_notification/email_notification_bloc.dart';
import 'package:tradevigil/features/landing/presentation/pages/landing_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:tradevigil/features/alerts/presentation/pages/alerts_page.dart';
import 'package:tradevigil/features/settings/presentation/pages/settings_page.dart';
import 'package:tradevigil/features/menu/presentation/pages/menu_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/features/alerts/domain/usecases/get_user_active_alerts_paginated_usecase.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_bloc.dart';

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

    // Si no está autenticado, mostrar la LandingPage
    if (!isAuthenticated) {
      return const LandingPage();
    }

    // Páginas principales de la aplicación
    const List<Widget> pages = <Widget>[
      AlertsPage(),
      HistoryAlertPage(),
      SettingsPage(),
      MenuPage(),
    ];

    return Scaffold(
      extendBody:
          true, // Permite que el contenido se extienda detrás del BottomNavigationBar
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F0C29),
              Color(0xFF302B63),
              Color(0xFF24243E),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.4),
            border: Border(
              top: BorderSide(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
          ),
          // Si deseas agregar un efecto de desenfoque en el fondo del bottomNavigationBar,
          // puedes envolver este Container en un BackdropFilter.
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.transparent,
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Iconify(
                  MaterialSymbols.candlestick_chart_outline_rounded,
                  color: _selectedIndex == 0 ? Colors.amber : Colors.grey,
                ),
                label: 'Alertas',
              ),
              BottomNavigationBarItem(
                icon: Iconify(
                  MaterialSymbols.history,
                  color: _selectedIndex == 1 ? Colors.amber : Colors.grey,
                ),
                label: 'Historial',
              ),
              BottomNavigationBarItem(
                icon: Iconify(
                  MaterialSymbols.settings,
                  color: _selectedIndex == 2 ? Colors.amber : Colors.grey,
                ),
                label: 'Ajustes',
              ),
              BottomNavigationBarItem(
                icon: Iconify(
                  MaterialSymbols.menu,
                  color: _selectedIndex == 3 ? Colors.amber : Colors.grey,
                ),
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
            selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.normal, color: Colors.amber),
            unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.normal, color: Colors.grey),
            elevation: 0,
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: FloatingActionButton(
          backgroundColor: Colors.cyanAccent.withOpacity(0.8),
          onPressed: () {
            // Acción al presionar FAB
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              useSafeArea: true,
              backgroundColor: Colors.transparent,
              builder: (BuildContext context) {
                return CreateAlertPage.builder(context);
              },
            );
          },
          tooltip: 'Acción FAB',
          child: const Icon(Icons.alarm_add, color: Colors.white),
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
}
