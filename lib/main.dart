import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/material_symbols.dart';
import 'package:tradevigil/core/service/firebase_service.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/theme/app_theme.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/core/utils/notification_helper.dart';
import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_bloc.dart';
import 'package:tradevigil/features/alert_history/presentation/pages/alert_history_page.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/pages/create_alert_page.dart';
import 'package:tradevigil/features/auth/domain/usecases/login_usecase.dart';
import 'package:tradevigil/features/auth/domain/usecases/register_usecase.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/login_bloc.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/signup_bloc.dart';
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
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // MobileAds.instance.initialize();
  await setupDependencies();
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await Firebase.initializeApp();

  // Inicializar NotificationHelper junto con Firebase
  await sl<NotificationHelper>().init();
  await sl<FirebaseService>().init();

  runApp(const MyApp());
  FlutterNativeSplash.remove();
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
        BlocProvider<AlertHistoryBloc>(
          create: (context) => AlertHistoryBloc(
            getAlertHistoryPaginatedUseCase: sl(),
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
        builder: (context, child) =>
            FuturisticBackground(child: child ?? const SizedBox()),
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

  // Lista de páginas principales
  final List<Widget> _pages = const [
    AlertsPage(),
    AlertHistoryPage(),
    SettingsPage(),
    MenuPage(),
  ];

  void _onItemTapped(int index) {
    if (index == 2) {
      // Mostrar SettingsPage como modal de pantalla completa
      showModalBottomSheet(
        useSafeArea: true,
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const SettingsPage(),
      );
      return;
    }
    if (index == 3) {
      // Mostrar MenuPage como modal de pantalla completa
      showModalBottomSheet(
        useSafeArea: true,
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => const MenuPage(),
      );
      return;
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final bool isAuthenticated = authState is Authenticated;
    if (!isAuthenticated) {
      return const LandingPage();
    }
    return Scaffold(
      extendBody: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withOpacity(0.6),
              blurRadius: 30,
              spreadRadius: -5,
            ),
          ],
        ),
        child: SizedBox(
          width: 55,
          height: 55,
          child: FloatingActionButton(
            shape: const CircleBorder(), // Asegura una forma circular completa
            backgroundColor: Colors.cyanAccent.withOpacity(0.75),
            onPressed: () {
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
            tooltip: 'Crear Alerta',
            child: Iconify(
              MaterialSymbols.alarm_add_outline_rounded,
              color: Colors.white,
              size: 35,
            ),
          ),
        ),
      ),
      body: Container(
        color: Color(0xFF050716),
        // color: Color.fromARGB(255, 28, 21, 66),
        // color: Color(0xFF24243E),

        // decoration: const BoxDecoration(
        //   gradient: LinearGradient(
        //     colors: [
        //       Color(0xFF0F0C29),
        //       Color(0xFF302B63),
        //       Color(0xFF24243E),
        //     ],
        //     begin: Alignment.topLeft,
        //     end: Alignment.bottomRight,
        //   ),
        // ),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white.withOpacity(0.03),
        shape: const CircularNotchedRectangle(),
        notchMargin: 10.0,
        child: SizedBox(
          height: 40.0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              IconButton(
                onPressed: () => _onItemTapped(0),
                icon: Iconify(
                  MaterialSymbols.candlestick_chart_outline_rounded,
                  color: _selectedIndex == 0 ? Colors.cyanAccent : Colors.grey,
                  size: 25,
                ),
              ),
              IconButton(
                onPressed: () => _onItemTapped(1),
                icon: Iconify(
                  MaterialSymbols.history,
                  color: _selectedIndex == 1 ? Colors.cyanAccent : Colors.grey,
                  size: 25,
                ),
              ),
              const SizedBox(width: 40), // Espacio para el FAB centrado
              IconButton(
                onPressed: () => _onItemTapped(2),
                icon: Iconify(
                  MaterialSymbols.settings,
                  color: _selectedIndex == 2 ? Colors.cyanAccent : Colors.grey,
                  size: 25,
                ),
              ),
              IconButton(
                onPressed: () => _onItemTapped(3),
                icon: Iconify(
                  MaterialSymbols.menu,
                  color: _selectedIndex == 3 ? Colors.cyanAccent : Colors.grey,
                  size: 25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
