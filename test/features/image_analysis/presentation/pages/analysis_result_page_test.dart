import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_result_page.dart';

void main() {
  group('AnalysisResultPage', () {
    testWidgets('should display analysis result page correctly', (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(
        const MaterialApp(
          home: AnalysisResultPage(),
        ),
      );

      // assert
      expect(find.text('Analysis Result'), findsOneWidget);
      expect(find.text('View detailed technical analysis results'), findsOneWidget);
      expect(find.byIcon(Icons.assessment_outlined), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('should navigate back when back button is pressed', (WidgetTester tester) async {
      // arrange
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
                        builder: (_) => const AnalysisResultPage(),
                      ),
                    );
                  },
                  child: const Text('Go to Analysis Result'),
                ),
              );
            },
          ),
        ),
      );

      // act - navigate to analysis result page
      await tester.tap(find.text('Go to Analysis Result'));
      await tester.pumpAndSettle();

      // verify we're on the analysis result page
      expect(find.text('Analysis Result'), findsOneWidget);

      // act - tap back button
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // assert - should be back to original page
      expect(find.text('Go to Analysis Result'), findsOneWidget);
      expect(find.text('Analysis Result'), findsNothing);
    });

    testWidgets('should have consistent futuristic theme styling', (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(
        const MaterialApp(
          home: AnalysisResultPage(),
        ),
      );

      // assert - check theme consistency
      final titleText = tester.widget<Text>(find.text('Analysis Result'));
      expect(titleText.style?.color, Colors.white);
      expect(titleText.style?.fontSize, 24);
      expect(titleText.style?.fontWeight, FontWeight.bold);

      final subtitleText = tester.widget<Text>(find.text('View detailed technical analysis results'));
      expect(subtitleText.style?.color, Colors.white70);
      expect(subtitleText.style?.fontSize, 16);

      // Check for cyan icon color
      final icon = tester.widget<Icon>(find.byIcon(Icons.assessment_outlined));
      expect(icon.color, Colors.cyan);
      expect(icon.size, 80);
    });
  });
}