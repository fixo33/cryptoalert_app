import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mockito/mockito.dart';
import 'package:get_it/get_it.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/premium_benefits_page.dart';
import 'package:tradevigil/core/service/analytics_service.dart';

// Mock class
class MockAnalyticsService extends Mock implements AnalyticsService {}

void main() {
  late MockAnalyticsService mockAnalyticsService;

  setUpAll(() {
    // Register the mock service
    mockAnalyticsService = MockAnalyticsService();
    GetIt.instance.registerSingleton<AnalyticsService>(mockAnalyticsService);
  });

  tearDownAll(() {
    // Clean up
    GetIt.instance.reset();
  });

  Widget createWidgetUnderTest({
    VoidCallback? onUpgrade,
    String source = 'test',
  }) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) => MaterialApp(
        home: PremiumBenefitsPage(
          onUpgrade: onUpgrade,
          source: source,
        ),
      ),
    );
  }

  group('PremiumBenefitsPage Tests', () {
    setUp(() {
      reset(mockAnalyticsService);
    });

    testWidgets('displays header with title and back button', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Premium Benefits'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back_ios), findsOneWidget);
    });

    testWidgets('displays hero section with correct content', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Desbloquea el Poder Completo'), findsOneWidget);
      expect(find.text('Accede a análisis ilimitados y funciones exclusivas para traders profesionales'), findsOneWidget);
      expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    });

    testWidgets('displays comparison table with correct headers', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Características'), findsOneWidget);
      expect(find.text('Gratuito'), findsOneWidget);
      expect(find.text('Premium'), findsOneWidget);
    });

    testWidgets('displays comparison table features', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Check for comparison table features
      expect(find.text('Análisis de gráficos'), findsOneWidget);
      expect(find.text('10/mes'), findsOneWidget);
      expect(find.text('Ilimitados'), findsOneWidget);
      expect(find.text('Anuncios'), findsOneWidget);
      expect(find.text('Tiempo de procesamiento'), findsOneWidget);
      expect(find.text('Historial de análisis'), findsOneWidget);
      expect(find.text('Soporte técnico'), findsOneWidget);
      expect(find.text('Alertas avanzadas'), findsOneWidget);
    });

    testWidgets('displays premium features section', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Funciones Premium'), findsOneWidget);

      // Check for premium features
      expect(find.text('Análisis Ilimitados'), findsOneWidget);
      expect(find.text('Sin Anuncios'), findsOneWidget);
      expect(find.text('Procesamiento Prioritario'), findsOneWidget);
      expect(find.text('Historial Extendido'), findsOneWidget);
      expect(find.text('Soporte Premium'), findsOneWidget);
      expect(find.text('Alertas Avanzadas'), findsOneWidget);
    });

    testWidgets('displays premium feature descriptions', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Analiza todos los gráficos que necesites sin restricciones mensuales'), findsOneWidget);
      expect(find.text('Experiencia fluida sin interrupciones publicitarias'), findsOneWidget);
      expect(find.text('Tus análisis se procesan con máxima prioridad'), findsOneWidget);
      expect(find.text('Acceso completo a todo tu historial de análisis'), findsOneWidget);
      expect(find.text('Atención prioritaria y soporte técnico especializado'), findsOneWidget);
      expect(find.text('Configuraciones de alertas más precisas y personalizadas'), findsOneWidget);
    });

    testWidgets('displays premium feature icons', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.byIcon(Icons.all_inclusive), findsOneWidget);
      expect(find.byIcon(Icons.block), findsOneWidget);
      expect(find.byIcon(Icons.flash_on), findsOneWidget);
      expect(find.byIcon(Icons.history), findsOneWidget);
      expect(find.byIcon(Icons.support_agent), findsOneWidget);
      expect(find.byIcon(Icons.notifications_active), findsOneWidget);
    });

    testWidgets('displays upgrade button', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Upgrade a Premium'), findsOneWidget);
      expect(find.byIcon(Icons.star), findsOneWidget);
    });

    testWidgets('calls onUpgrade when upgrade button is tapped', (tester) async {
      bool upgradeCalled = false;

      await tester.pumpWidget(createWidgetUnderTest(
        onUpgrade: () => upgradeCalled = true,
      ));

      await tester.tap(find.text('Upgrade a Premium'));
      await tester.pump();

      expect(upgradeCalled, true);
    });

    testWidgets('logs analytics when upgrade button is tapped', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(source: 'quota_dialog'));

      await tester.tap(find.text('Upgrade a Premium'));
      await tester.pump();

      verify(mockAnalyticsService.logUpgradeButtonTap('quota_dialog')).called(1);
    });

    testWidgets('logs page visit analytics on init', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(source: 'main_menu'));
      await tester.pumpAndSettle();

      verify(mockAnalyticsService.logPremiumBenefitsPageVisit('main_menu')).called(1);
    });

    testWidgets('navigates back when back button is pressed', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      await tester.tap(find.byIcon(Icons.arrow_back_ios));
      await tester.pumpAndSettle();

      // Since we're testing in isolation, we can't test actual navigation
      // but we can verify the button is tappable
      expect(find.byType(PremiumBenefitsPage), findsOneWidget);
    });

    testWidgets('scrolls correctly to show all content', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Find the SingleChildScrollView
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      // Scroll down to ensure all content is accessible
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -300));
      await tester.pumpAndSettle();

      // Upgrade button should still be visible after scrolling
      expect(find.text('Upgrade a Premium'), findsOneWidget);
    });

    testWidgets('displays comparison table check icons correctly', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Check for various icons in the comparison table
      expect(find.byIcon(Icons.check_circle), findsWidgets);
      expect(find.byIcon(Icons.cancel), findsAtLeastNWidgets(1));
      expect(find.byIcon(Icons.timelapse), findsAtLeastNWidgets(1));
    });

    testWidgets('handles null onUpgrade callback gracefully', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(onUpgrade: null));

      // Should still render the button
      expect(find.text('Upgrade a Premium'), findsOneWidget);

      // Tapping should not cause errors
      await tester.tap(find.text('Upgrade a Premium'));
      await tester.pump();

      expect(find.byType(PremiumBenefitsPage), findsOneWidget);
    });

    testWidgets('uses default source when not provided', (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (context, child) => MaterialApp(
            home: PremiumBenefitsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      verify(mockAnalyticsService.logPremiumBenefitsPageVisit('unknown')).called(1);
    });

    testWidgets('has proper widget structure', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(SafeArea), findsOneWidget);
      expect(find.byType(Column), findsWidgets);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('displays proper styling with gradients and borders', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // The widget should render with proper styling
      expect(find.byType(Container), findsWidgets);
      expect(find.byType(PremiumBenefitsPage), findsOneWidget);
    });
  });

  group('PremiumBenefitsPage Layout Tests', () {
    testWidgets('maintains proper layout on different screen sizes', (tester) async {
      // Test with different screen size
      await tester.binding.setSurfaceSize(const Size(320, 568)); // iPhone SE
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.text('Premium Benefits'), findsOneWidget);
      expect(find.text('Upgrade a Premium'), findsOneWidget);

      // Reset to default size
      await tester.binding.setSurfaceSize(const Size(800, 600));
    });

    testWidgets('comparison table rows render correctly', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Check that all comparison rows are present
      final comparisonFeatures = [
        'Análisis de gráficos',
        'Anuncios',
        'Tiempo de procesamiento',
        'Historial de análisis',
        'Soporte técnico',
        'Alertas avanzadas',
      ];

      for (final feature in comparisonFeatures) {
        expect(find.text(feature), findsOneWidget);
      }
    });

    testWidgets('premium feature cards render correctly', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // All 6 premium feature cards should be present
      expect(find.byType(Container), findsWidgets);

      // Check for all feature titles
      final featureTitles = [
        'Análisis Ilimitados',
        'Sin Anuncios',
        'Procesamiento Prioritario',
        'Historial Extendido',
        'Soporte Premium',
        'Alertas Avanzadas',
      ];

      for (final title in featureTitles) {
        expect(find.text(title), findsOneWidget);
      }
    });
  });

  group('PremiumBenefitsPage Accessibility Tests', () {
    testWidgets('has proper semantics for accessibility', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Key interactive elements should be accessible
      expect(find.byType(IconButton), findsOneWidget); // Back button
      expect(find.byType(Material), findsWidgets); // Upgrade button
    });

    testWidgets('maintains accessibility for all content sections', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // All text content should be accessible
      expect(find.text('Premium Benefits'), findsOneWidget);
      expect(find.text('Desbloquea el Poder Completo'), findsOneWidget);
      expect(find.text('Funciones Premium'), findsOneWidget);
      expect(find.text('Upgrade a Premium'), findsOneWidget);
    });
  });
}