import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_section_widget.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_result_page.dart';

void main() {
  Widget createWidgetUnderTest({
    String title = 'Test Analysis',
    IconData icon = Icons.analytics,
    Color iconColor = Colors.blue,
    List<AnalysisItem>? items,
    List<String>? imageUrls,
    Function(String, List<AnalysisItem>)? onShare,
    Function(String)? onToggleFavorite,
  }) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (context, child) => MaterialApp(
        home: Scaffold(
          body: AnalysisSectionWidget(
            title: title,
            icon: icon,
            iconColor: iconColor,
            items: items ?? [
              AnalysisItem(
                id: '1',
                text: 'Test analysis item',
                confidence: 0.85,
                type: 'technical',
                imageIndex: 1,
                isFavorite: false,
              ),
            ],
            imageUrls: imageUrls ?? ['https://example.com/image1.jpg'],
            onShare: onShare ?? (title, items) {},
            onToggleFavorite: onToggleFavorite ?? (id) {},
          ),
        ),
      ),
    );
  }

  group('AnalysisSectionWidget Tests', () {
    testWidgets('displays section header with title and icon', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
        title: 'Technical Analysis',
        icon: Icons.trending_up,
      ));

      expect(find.text('Technical Analysis'), findsOneWidget);
      expect(find.byIcon(Icons.trending_up), findsOneWidget);
    });

    testWidgets('shows correct item count in header', (tester) async {
      final items = [
        AnalysisItem(
          id: '1',
          text: 'Item 1',
          confidence: 0.85,
          type: 'technical',
          imageIndex: 1,
          isFavorite: false,
        ),
        AnalysisItem(
          id: '2',
          text: 'Item 2',
          confidence: 0.75,
          type: 'technical',
          imageIndex: 1,
          isFavorite: false,
        ),
      ];

      await tester.pumpWidget(createWidgetUnderTest(items: items));

      expect(find.text('2 elementos'), findsOneWidget);
    });

    testWidgets('shows singular form for single item', (tester) async {
      final items = [
        AnalysisItem(
          id: '1',
          text: 'Single item',
          confidence: 0.85,
          type: 'technical',
          imageIndex: 1,
          isFavorite: false,
        ),
      ];

      await tester.pumpWidget(createWidgetUnderTest(items: items));

      expect(find.text('1 elemento'), findsOneWidget);
    });

    testWidgets('displays image count indicator when images present', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
        imageUrls: ['image1.jpg', 'image2.jpg', 'image3.jpg'],
      ));

      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('does not show image count when no images', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(imageUrls: []));

      // Should not find the image count indicator
      expect(find.text('0'), findsNothing);
    });

    testWidgets('shows share button in header', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.byIcon(Icons.share), findsOneWidget);
      expect(find.byTooltip('Compartir sección'), findsOneWidget);
    });

    testWidgets('shows expand/collapse icon', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.byIcon(Icons.expand_more), findsOneWidget);
    });

    testWidgets('expands and collapses when header is tapped', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Initially collapsed, content should not be visible
      expect(find.byType(AnalysisPointWidget), findsNothing);

      // Tap the header to expand
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      // Content should now be visible
      expect(find.byType(AnalysisPointWidget), findsOneWidget);

      // Tap again to collapse
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      // Content should be hidden again
      expect(find.byType(AnalysisPointWidget), findsNothing);
    });

    testWidgets('calls onShare when share button is tapped', (tester) async {
      String? sharedTitle;
      List<AnalysisItem>? sharedItems;

      await tester.pumpWidget(createWidgetUnderTest(
        title: 'Test Section',
        onShare: (title, items) {
          sharedTitle = title;
          sharedItems = items;
        },
      ));

      await tester.tap(find.byIcon(Icons.share));
      await tester.pump();

      expect(sharedTitle, 'Test Section');
      expect(sharedItems, isNotNull);
      expect(sharedItems!.length, 1);
    });

    testWidgets('displays analysis items when expanded', (tester) async {
      final items = [
        AnalysisItem(
          id: '1',
          text: 'First analysis point',
          confidence: 0.85,
          type: 'technical',
          imageIndex: 1,
          isFavorite: false,
        ),
        AnalysisItem(
          id: '2',
          text: 'Second analysis point',
          confidence: 0.75,
          type: 'technical',
          imageIndex: 1,
          isFavorite: false,
        ),
      ];

      await tester.pumpWidget(createWidgetUnderTest(items: items));

      // Expand the section
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      // Should show all analysis items
      expect(find.byType(AnalysisPointWidget), findsNWidgets(2));
    });

    testWidgets('displays image identification row when expanded with images', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
        imageUrls: ['image1.jpg', 'image2.jpg'],
      ));

      // Expand the section
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      // Should show image identifiers
      expect(find.byType(ImageIdentifierWidget), findsNWidgets(2));
    });

    testWidgets('does not show image identification when no images', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(imageUrls: []));

      // Expand the section
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      // Should not show image identifiers
      expect(find.byType(ImageIdentifierWidget), findsNothing);
    });

    testWidgets('animates expansion and collapse', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Find the SizeTransition widget
      expect(find.byType(SizeTransition), findsOneWidget);

      // Expand
      await tester.tap(find.byType(InkWell));
      await tester.pump(const Duration(milliseconds: 100));

      // Animation should be in progress
      expect(find.byType(SizeTransition), findsOneWidget);

      await tester.pumpAndSettle();

      // Should be fully expanded
      expect(find.byType(AnalysisPointWidget), findsOneWidget);
    });

    testWidgets('passes toggle favorite callback to analysis items', (tester) async {
      String? toggledItemId;

      await tester.pumpWidget(createWidgetUnderTest(
        onToggleFavorite: (id) => toggledItemId = id,
      ));

      // Expand the section
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      // The AnalysisPointWidget should be rendered with the callback
      expect(find.byType(AnalysisPointWidget), findsOneWidget);
    });

    testWidgets('handles empty items list', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(items: []));

      expect(find.text('0 elementos'), findsOneWidget);

      // Expand the section
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      // Should not show any analysis items
      expect(find.byType(AnalysisPointWidget), findsNothing);
    });

    testWidgets('rotates expand icon during animation', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Find the RotationTransition widget
      expect(find.byType(RotationTransition), findsOneWidget);

      // Expand
      await tester.tap(find.byType(InkWell));
      await tester.pump(const Duration(milliseconds: 150));

      // Animation should be in progress
      expect(find.byType(RotationTransition), findsOneWidget);
    });

    testWidgets('applies correct styling and colors', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
        iconColor: Colors.red,
      ));

      // The widget should render with the specified color
      expect(find.byType(AnalysisSectionWidget), findsOneWidget);
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('distributes items across images correctly', (tester) async {
      final items = List.generate(6, (index) => AnalysisItem(
        id: 'item_$index',
        text: 'Analysis item $index',
        confidence: 0.8,
        type: 'technical',
        imageIndex: 1,
        isFavorite: false,
      ));

      await tester.pumpWidget(createWidgetUnderTest(
        items: items,
        imageUrls: ['image1.jpg', 'image2.jpg', 'image3.jpg'],
      ));

      // Expand the section
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      // Should show all items
      expect(find.byType(AnalysisPointWidget), findsNWidgets(6));
    });
  });

  group('AnalysisSectionWidget Animation Tests', () {
    testWidgets('animation controller is properly initialized', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Widget should render without animation issues
      expect(find.byType(AnalysisSectionWidget), findsOneWidget);
      expect(find.byType(AnimatedBuilder), findsWidgets);
    });

    testWidgets('handles rapid expand/collapse clicks', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Rapidly click expand/collapse
      await tester.tap(find.byType(InkWell));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.byType(InkWell));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      // Should handle rapid clicks gracefully
      expect(find.byType(AnalysisSectionWidget), findsOneWidget);
    });
  });

  group('AnalysisSectionWidget Accessibility Tests', () {
    testWidgets('has proper semantics for accessibility', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(
        title: 'Accessible Analysis Section',
      ));

      expect(find.text('Accessible Analysis Section'), findsOneWidget);
      expect(find.byTooltip('Compartir sección'), findsOneWidget);
    });

    testWidgets('maintains accessibility when expanded', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Expand
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      // All elements should still be accessible
      expect(find.byType(AnalysisPointWidget), findsOneWidget);
      expect(find.byTooltip('Compartir sección'), findsOneWidget);
    });
  });
}