import 'package:tradevigil/features/landing/presentation/pages/landing_page.dart';
import 'package:tradevigil/features/plans/presentation/pages/plans_page.dart';
import 'package:tradevigil/features/settings/presentation/pages/change_password_page.dart';
import 'package:tradevigil/main.dart';
import 'package:flutter/material.dart';
import 'package:tradevigil/features/auth/presentation/pages/login_page.dart';
import 'package:tradevigil/features/auth/presentation/pages/signup_page.dart';
import 'package:tradevigil/features/reset_password/presentation/pages/reset_password_page.dart';
import 'package:tradevigil/features/alerts/presentation/pages/alerts_page.dart';
import 'package:tradevigil/features/settings/presentation/pages/settings_page.dart';
import 'package:tradevigil/features/contact/presentation/pages/contact_us_page.dart';
import 'package:tradevigil/features/alert_history/presentation/pages/alert_history_page.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/chart_analysis_page.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_result_page.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_history_page.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
// Importar las demás páginas según corresponda

class Routes {
  static const String main = '/'; // Ruta principal
  static const String login = '/login';
  static const String signup = '/signup';
  static const String resetPassword = '/reset_password';
  static const String alerts = '/alerts';
  static const String settings = '/settings';
  static const String plans = '/plans'; // Nueva ruta para Plans
  static const String contact = '/contact'; // Nueva ruta para Contact Us
  static const String landing = '/landing'; // Nueva ruta para Landing
  static const String alertHistory =
      '/alert_history'; // Nueva ruta para Alert History
  // Agregar más rutas según se necesite
  static const String changePassword =
      '/change_password'; // Nueva ruta para Change Password
  static const String chartAnalysis = '/chart_analysis';
  static const String analysisResult = '/analysis_result';
  static const String analysisHistory = '/analysis_history';

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case signup:
        return MaterialPageRoute(builder: (_) => const SignUpPage());
      case resetPassword:
        return MaterialPageRoute(builder: (_) => const ResetPasswordPage());
      case alerts:
        return MaterialPageRoute(builder: (_) => const AlertsPage());
      case Routes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsPage());
      case Routes.main:
        return MaterialPageRoute(builder: (_) => const MainPage());
      case Routes.contact:
        return MaterialPageRoute(builder: (_) => const ContactUsPage());
      case Routes.plans:
        return MaterialPageRoute(
          builder: (_) => const PlansPage(),
        );
      case landing:
        return MaterialPageRoute(builder: (_) => const LandingPage());
      case alertHistory:
        return MaterialPageRoute(builder: (_) => const AlertHistoryPage());
      case changePassword:
        return MaterialPageRoute(
          builder: (_) => const ChangePasswordPage(),
        );
      case chartAnalysis:
        return MaterialPageRoute(builder: (_) => const ChartAnalysisPage());
      case analysisResult:
        final analysis = settings.arguments as ChartAnalysis?;
        return MaterialPageRoute(
          builder: (_) => AnalysisResultPage(analysis: analysis),
        );
      case Routes.analysisHistory:
        return MaterialPageRoute(builder: (_) => const AnalysisHistoryPage());
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Ruta no definida')),
          ),
        );
    }
  }
}

// routes: {
//   '/': (context) => const MainPage(),
//   '/alerts': (context) => const AlertsPage(),
//   '/settings': (context) =>
//       const SettingsPage(), // Añadir ruta para SettingsPage
//   '/account_settings': (context) => const AccountSettingsPage(),
//   '/general_settings': (context) => const GeneralSettingsPage(),
//   '/notification_settings': (context) =>
//       const NotificationSettingsPage(),
// }
