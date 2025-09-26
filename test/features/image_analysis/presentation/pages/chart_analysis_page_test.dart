import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/chart_analysis_page.dart';

void main() {
  group('ChartAnalysisPage', () {
    testWidgets('should display chart analysis page correctly', (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(
        const MaterialApp(
          home: ChartAnalysisPage(),
        ),
      );

      // assert
      expect(find.text('Chart Analysis'), findsOneWidget);
      expect(find.text('Upload your charts for technical analysis'), findsOneWidget);
      expect(find.byIcon(Icons.analytics_outlined), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('should navigate back when back button is pressed', (WidgetTester tester) async {
      // arrange
      bool navigationCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChartAnalysisPage(),
                      ),
                    );
                  },
                  child: const Text('Go to Chart Analysis'),
                ),
              );
            },
          ),
          onGenerateRoute: (settings) {
            if (settings.name == '/') {
              navigationCalled = true;
            }
            return null;
          },
        ),
      );

      // act - navigate to chart analysis page
      await tester.tap(find.text('Go to Chart Analysis'));
      await tester.pumpAndSettle();

      // verify we're on the chart analysis page
      expect(find.text('Chart Analysis'), findsOneWidget);

      // act - tap back button
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // assert - should be back to original page
      expect(find.text('Go to Chart Analysis'), findsOneWidget);
      expect(find.text('Chart Analysis'), findsNothing);
    });

    testWidgets('should have consistent theme styling', (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(
        const MaterialApp(
          home: ChartAnalysisPage(),
        ),
      );

      // assert - check for futuristic background
      expect(find.byType(Scaffold), findsOneWidget);

      // Check for white text color (futuristic theme)
      final titleText = tester.widget<Text>(find.text('Chart Analysis'));
      expect(titleText.style?.color, Colors.white);
      expect(titleText.style?.fontSize, 24);
      expect(titleText.style?.fontWeight, FontWeight.bold);

      final subtitleText = tester.widget<Text>(find.text('Upload your charts for technical analysis'));
      expect(subtitleText.style?.color, Colors.white70);
      expect(subtitleText.style?.fontSize, 16);

      // Check for cyan icon color (futuristic theme)
      final icon = tester.widget<Icon>(find.byIcon(Icons.analytics_outlined));
      expect(icon.color, Colors.cyan);
      expect(icon.size, 80);
    });

    testWidgets('should be responsive to different screen sizes', (WidgetTester tester) async {
      // arrange - set a specific screen size
      await tester.binding.setSurfaceSize(const Size(600, 800));

      // act
      await tester.pumpWidget(
        const MaterialApp(
          home: ChartAnalysisPage(),
        ),
      );

      // assert
      expect(find.text('Chart Analysis'), findsOneWidget);
      expect(find.byIcon(Icons.analytics_outlined), findsOneWidget);

      // Clean up
      await tester.binding.setSurfaceSize(null);
    });
  });
}