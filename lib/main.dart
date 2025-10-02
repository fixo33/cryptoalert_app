import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:iconify_flutter/iconify_flutter.dart';
import 'package:iconify_flutter/icons/material_symbols.dart';
import 'package:tradevigil/core/service/ad_interstitial_manager.dart';
import 'package:tradevigil/core/service/firebase_service.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/routes/app_routes.dart';
import 'package:tradevigil/core/service/subscription_status_manager.dart';
import 'package:tradevigil/core/theme/app_theme.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';
import 'package:tradevigil/core/utils/notification_helper.dart';
import 'package:tradevigil/features/alert_history/presentation/bloc/alert_history_bloc.dart';
import 'package:tradevigil/features/alert_history/presentation/pages/alert_history_page.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/alerts_bloc/alerts_bloc.dart';
import 'package:tradevigil/features/alerts/presentation/pages/create_alert_page.dart';
import 'package:tradevigil/features/auth/domain/usecases/register_usecase.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/auth_bloc.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/login_bloc.dart';
import 'package:tradevigil/features/auth/presentation/bloc/blocs/signup_bloc.dart';
import 'package:tradevigil/features/plans/presentation/bloc/plans_bloc.dart';
import 'package:tradevigil/features/settings/presentation/bloc/email_notification/email_notification_bloc.dart';
import 'package:tradevigil/features/landing/presentation/pages/landing_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:tradevigil/features/alerts/presentation/pages/alerts_page.dart';
import 'package:tradevigil/features/more/presentation/pages/more_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/features/alerts/domain/usecases/get_user_active_alerts_paginated_usecase.dart';
import 'package:tradevigil/features/alerts/presentation/bloc/active_alerts_bloc/active_alerts_bloc.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_event.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'package:tradevigil/features/subscriptions/presentation/bloc/alert_limit_bloc/alert_limit_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/analysis_history_bloc/analysis_history_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/quota_bloc/quota_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/favorites_bloc/favorites_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/chart_analysis_page.dart';
import 'package:tradevigil/shared/presentation/widgets/main_scaffold.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  await SubscriptionStatusManager().refresh(); // Refresca al iniciar
  MobileAds.instance.initialize();

  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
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
          create: (context) => LoginBloc(
            loginUseCase: sl(),
            loginWithGoogleUseCase: sl(),
          ),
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
        BlocProvider<AlertLimitBloc>(
          create: (context) => sl<AlertLimitBloc>(),
        ),
        BlocProvider<PlansBloc>(
          create: (context) => sl<PlansBloc>(),
        ),
        BlocProvider<ChartAnalysisBloc>(
          create: (context) => sl<ChartAnalysisBloc>(),
        ),
        BlocProvider<AnalysisHistoryBloc>(
          create: (context) => sl<AnalysisHistoryBloc>(),
        ),
        BlocProvider<QuotaBloc>(
          create: (context) => sl<QuotaBloc>(),
        ),
        BlocProvider<FavoritesBloc>(
          create: (context) => sl<FavoritesBloc>()..add(const LoadFavorites()),
        ),
      ],
      child: MaterialApp(
        title: 'TradeVigil',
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

class _MainPageState extends State<MainPage> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    AlertsPage(),
    AlertHistoryPage(),
    ChartAnalysisPage(),
    MorePage(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Chequeo inicial del límite de alertas
    Future.microtask(() {
      context.read<AlertLimitBloc>().add(CheckAlertLimitEvent());
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SubscriptionStatusManager()
          .refresh(); // Refresca al volver a primer plano
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    // Chequeo al cambiar de sección
    context.read<AlertLimitBloc>().add(CheckAlertLimitEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is! Authenticated) {
          // Si el usuario ya no está autenticado (ej. cerró sesión),
          // cerramos todas las rutas que estén por encima de la página principal,
          // como los modales de configuración o cualquier otra página.
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        }
      },
      child: Builder(builder: (context) {
        final authState = context.watch<AuthBloc>().state;

        if (authState is AuthLoading) {
          return const SizedBox.shrink();
        }
        FlutterNativeSplash.remove();

        final bool isAuthenticated = authState is Authenticated;
        if (!isAuthenticated) {
          return const LandingPage();
        }
        return MainScaffold(
          body: _pages[_selectedIndex],
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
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
                shape: const CircleBorder(),
                backgroundColor: Colors.cyanAccent.withOpacity(0.75),
                onPressed: () {
                  sl<AdInterstitialManager>().showIfAllowed(context,
                      onAdClosed: () {
                    // Acción a ejecutar después del anuncio, por ejemplo abrir un modal.
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreateAlertPage.builder(context),
                      ),
                    );
                  });
                },
                tooltip: 'Create Alert',
                child: Iconify(
                  MaterialSymbols.alarm_add_outline_rounded,
                  color: Colors.white,
                  size: 35,
                ),
              ),
            ),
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
                      color:
                          _selectedIndex == 0 ? Colors.cyanAccent : Colors.grey,
                      size: 25,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _onItemTapped(1),
                    icon: Iconify(
                      MaterialSymbols.history,
                      color:
                          _selectedIndex == 1 ? Colors.cyanAccent : Colors.grey,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 40),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton(
                        onPressed: () => _onItemTapped(2),
                        icon: Iconify(
                          MaterialSymbols.analytics_outline_rounded,
                          color: _selectedIndex == 2
                              ? Colors.cyanAccent
                              : Colors.grey,
                          size: 25,
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.red.withOpacity(0.3),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Text(
                            'New',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => _onItemTapped(3),
                    icon: Iconify(
                      MaterialSymbols.menu,
                      color:
                          _selectedIndex == 3 ? Colors.cyanAccent : Colors.grey,
                      size: 25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
