import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/quota_limit_dialog.dart';

void main() {
  Widget createWidgetUnderTest({
    required AnalysisQuota quota,
    VoidCallback? onUpgrade,
    VoidCallback? onWatchAd,
    VoidCallback? onCancel,
  }) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) => MaterialApp(
        home: Scaffold(
          body: Container(
            height: 1200, // Make it taller to accommodate the dialog
            child: QuotaLimitDialog(
              quota: quota,
              onUpgrade: onUpgrade ?? () {},
              onWatchAd: onWatchAd ?? () {},
              onCancel: onCancel ?? () {},
            ),
          ),
        ),
      ),
    );
  }

  group('QuotaLimitDialog Widget Tests', () {
    final testDate = DateTime(2024, 1, 1);

    final hobbyQuota = AnalysisQuota(
      totalQuota: 10,
      usedQuota: 10,
      remainingQuota: 0,
      resetDate: testDate,
      planType: 'hobby',
      isUnlimited: false,
    );

    final premiumQuota = AnalysisQuota(
      totalQuota: 999999,
      usedQuota: 100,
      remainingQuota: 999899,
      resetDate: testDate,
      planType: 'premium',
      isUnlimited: true,
    );

    testWidgets('displays quota limit dialog with correct title', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(quota: hobbyQuota));

      expect(find.text('Análisis Limitado'), findsOneWidget);
      expect(find.text('Has alcanzado tu límite de 10 análisis.'), findsOneWidget);
    });

    testWidgets('shows ad option for hobby users', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(quota: hobbyQuota));

      expect(find.text('Ver Anuncio'), findsOneWidget);
      expect(find.text('Obtén 1 análisis adicional'), findsOneWidget);
    });

    testWidgets('shows upgrade button', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(quota: hobbyQuota));

      expect(find.text('Upgrade a Premium'), findsOneWidget);
    });

    testWidgets('shows cancel button', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(quota: hobbyQuota));

      expect(find.text('Cancelar'), findsOneWidget);
    });

    testWidgets('calls onWatchAd when ad button is tapped', (tester) async {
      bool adCallbackCalled = false;

      await tester.pumpWidget(createWidgetUnderTest(
        quota: hobbyQuota,
        onWatchAd: () => adCallbackCalled = true,
      ));

      // Scroll to make the button visible if needed
      await tester.scrollUntilVisible(find.text('Ver Anuncio'), 100);
      await tester.tap(find.text('Ver Anuncio'));
      await tester.pump();

      expect(adCallbackCalled, true);
    });

    testWidgets('calls onUpgrade when upgrade button is tapped', (tester) async {
      bool upgradeCallbackCalled = false;

      await tester.pumpWidget(createWidgetUnderTest(
        quota: hobbyQuota,
        onUpgrade: () => upgradeCallbackCalled = true,
      ));

      await tester.scrollUntilVisible(find.text('Upgrade a Premium'), 100);
      await tester.tap(find.text('Upgrade a Premium'));
      await tester.pump();

      expect(upgradeCallbackCalled, true);
    });

    testWidgets('calls onCancel when cancel button is tapped', (tester) async {
      bool cancelCallbackCalled = false;

      await tester.pumpWidget(createWidgetUnderTest(
        quota: hobbyQuota,
        onCancel: () => cancelCallbackCalled = true,
      ));

      await tester.scrollUntilVisible(find.text('Cancelar'), 100);
      await tester.tap(find.text('Cancelar'));
      await tester.pump();

      expect(cancelCallbackCalled, true);
    });

    testWidgets('does not show ad option for premium users', (tester) async {
      final premiumQuotaExceeded = AnalysisQuota(
        totalQuota: 999999,
        usedQuota: 999999,
        remainingQuota: 0,
        resetDate: testDate,
        planType: 'premium',
        isUnlimited: true, // Even though exceeded, premium should be unlimited
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: premiumQuotaExceeded));

      expect(find.text('Ver Anuncio'), findsNothing);
      expect(find.text('o'), findsNothing);
    });
  });
}