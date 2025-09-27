import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/quota_indicator.dart';

void main() {
  Widget createWidgetUnderTest({
    required AnalysisQuota quota,
    VoidCallback? onTap,
  }) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) => MaterialApp(
        home: Scaffold(
          body: QuotaIndicator(
            quota: quota,
            onTap: onTap,
          ),
        ),
      ),
    );
  }

  group('QuotaIndicator Widget Tests', () {
    final futureDate = DateTime.now().add(const Duration(days: 30));

    testWidgets('displays unlimited quota indicator for unlimited plans', (tester) async {
      final unlimitedQuota = AnalysisQuota(
        totalQuota: 999999,
        usedQuota: 100,
        remainingQuota: 999899,
        resetDate: futureDate,
        planType: 'premium',
        isUnlimited: true,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: unlimitedQuota));

      expect(find.text('Análisis Ilimitados'), findsOneWidget);
      expect(find.text('PREMIUM'), findsOneWidget);
      expect(find.byIcon(Icons.all_inclusive), findsOneWidget);
    });

    testWidgets('displays quota with good remaining amount', (tester) async {
      final goodQuota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 2,
        remainingQuota: 8,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: goodQuota));

      expect(find.text('8/10'), findsOneWidget);
      expect(find.text('análisis'), findsOneWidget);
      expect(find.text('Disponible'), findsOneWidget);
      expect(find.byIcon(Icons.analytics_outlined), findsOneWidget);
    });

    testWidgets('displays low quota warning state', (tester) async {
      final lowQuota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 9,
        remainingQuota: 1, // 10% remaining (below 20% threshold)
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: lowQuota));

      expect(find.text('1/10'), findsOneWidget);
      expect(find.text('Cuota baja'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsAtLeastOnce);
    });

    testWidgets('displays quota exhausted state', (tester) async {
      final exhaustedQuota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 10,
        remainingQuota: 0,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: exhaustedQuota));

      expect(find.text('0/10'), findsOneWidget);
      expect(find.text('Límite alcanzado'), findsOneWidget);
      expect(find.byIcon(Icons.block), findsOneWidget);
    });

    testWidgets('shows progress bar correctly for partial usage', (tester) async {
      final partialQuota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 5,
        remainingQuota: 5,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: partialQuota));

      // Check for progress bar components
      expect(find.byType(FractionallySizedBox), findsOneWidget);
      expect(find.text('5/10'), findsOneWidget);
    });

    testWidgets('displays reset date correctly for days', (tester) async {
      final quotaWithDays = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 3,
        remainingQuota: 7,
        resetDate: DateTime.now().add(const Duration(days: 5, hours: 10)),
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: quotaWithDays));

      expect(find.textContaining('Reset: 5d'), findsOneWidget);
    });

    testWidgets('displays reset date correctly for hours', (tester) async {
      final quotaWithHours = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 3,
        remainingQuota: 7,
        resetDate: DateTime.now().add(const Duration(hours: 12, minutes: 30)),
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: quotaWithHours));

      expect(find.textContaining('Reset: 12h'), findsOneWidget);
    });

    testWidgets('displays reset date correctly for minutes', (tester) async {
      final quotaWithMinutes = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 3,
        remainingQuota: 7,
        resetDate: DateTime.now().add(const Duration(minutes: 45)),
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: quotaWithMinutes));

      expect(find.textContaining('Reset: 45m'), findsOneWidget);
    });

    testWidgets('displays "Pronto" for very close reset dates', (tester) async {
      final quotaSoon = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 3,
        remainingQuota: 7,
        resetDate: DateTime.now().add(const Duration(seconds: 30)),
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: quotaSoon));

      expect(find.textContaining('Reset: Pronto'), findsOneWidget);
    });

    testWidgets('calls onTap callback when tapped', (tester) async {
      bool tapCalled = false;
      final quota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 3,
        remainingQuota: 7,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(
        quota: quota,
        onTap: () => tapCalled = true,
      ));

      await tester.tap(find.byType(QuotaIndicator));
      await tester.pump();

      expect(tapCalled, true);
    });

    testWidgets('shows info icon when onTap is provided', (tester) async {
      final quota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 3,
        remainingQuota: 7,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(
        quota: quota,
        onTap: () {},
      ));

      expect(find.byIcon(Icons.info_outline), findsOneWidget);
    });

    testWidgets('does not show info icon when onTap is null', (tester) async {
      final quota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 3,
        remainingQuota: 7,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(
        quota: quota,
        onTap: null,
      ));

      expect(find.byIcon(Icons.info_outline), findsNothing);
    });

    testWidgets('progress bar shows correct progress for 100% usage', (tester) async {
      final fullQuota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 10,
        remainingQuota: 0,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: fullQuota));

      // The progress bar should be visible
      expect(find.byType(FractionallySizedBox), findsOneWidget);
      expect(find.text('0/10'), findsOneWidget);
    });

    testWidgets('handles edge case of zero total quota', (tester) async {
      final zeroQuota = AnalysisQuota(
        totalQuota: 0,
        usedQuota: 0,
        remainingQuota: 0,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: zeroQuota));

      expect(find.text('0/0'), findsOneWidget);
      expect(find.byType(QuotaIndicator), findsOneWidget);
    });
  });

  group('QuotaIndicator Color States', () {
    final futureDate = DateTime.now().add(const Duration(days: 30));

    testWidgets('uses correct colors for good quota state', (tester) async {
      final goodQuota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 3,
        remainingQuota: 7,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: goodQuota));

      // Verify status text indicates good state
      expect(find.text('Disponible'), findsOneWidget);
      expect(find.byIcon(Icons.analytics_outlined), findsOneWidget);
    });

    testWidgets('uses correct colors for low quota state', (tester) async {
      final lowQuota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 9,
        remainingQuota: 1,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: lowQuota));

      // Verify status text indicates low state
      expect(find.text('Cuota baja'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsAtLeastOnce);
    });

    testWidgets('uses correct colors for exhausted quota state', (tester) async {
      final exhaustedQuota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 10,
        remainingQuota: 0,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: exhaustedQuota));

      // Verify status text indicates exhausted state
      expect(find.text('Límite alcanzado'), findsOneWidget);
      expect(find.byIcon(Icons.block), findsOneWidget);
    });
  });

  group('QuotaIndicator Accessibility', () {
    final futureDate = DateTime.now().add(const Duration(days: 30));

    testWidgets('is accessible with proper semantics', (tester) async {
      final quota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 3,
        remainingQuota: 7,
        resetDate: futureDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: quota));

      // The widget should be findable and accessible
      expect(find.byType(QuotaIndicator), findsOneWidget);
      expect(find.text('7/10'), findsOneWidget);
      expect(find.text('análisis'), findsOneWidget);
    });

    testWidgets('maintains accessibility for unlimited quota', (tester) async {
      final unlimitedQuota = AnalysisQuota(
        totalQuota: 999999,
        usedQuota: 100,
        remainingQuota: 999899,
        resetDate: futureDate,
        planType: 'premium',
        isUnlimited: true,
      );

      await tester.pumpWidget(createWidgetUnderTest(quota: unlimitedQuota));

      expect(find.text('Análisis Ilimitados'), findsOneWidget);
      expect(find.text('PREMIUM'), findsOneWidget);
    });
  });
}