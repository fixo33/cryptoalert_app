import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_history_page.dart';

void main() {
  group('AnalysisHistoryPage', () {
    testWidgets('should display analysis history page correctly', (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(
        const MaterialApp(
          home: AnalysisHistoryPage(),
        ),
      );

      // assert
      expect(find.text('Analysis History'), findsOneWidget);
      expect(find.text('View your previous chart analyses'), findsOneWidget);
      expect(find.byIcon(Icons.history_outlined), findsOneWidget);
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
                        builder: (_) => const AnalysisHistoryPage(),
                      ),
                    );
                  },
                  child: const Text('Go to Analysis History'),
                ),
              );
            },
          ),
        ),
      );

      // act - navigate to analysis history page
      await tester.tap(find.text('Go to Analysis History'));
      await tester.pumpAndSettle();

      // verify we're on the analysis history page
      expect(find.text('Analysis History'), findsOneWidget);

      // act - tap back button
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // assert - should be back to original page
      expect(find.text('Go to Analysis History'), findsOneWidget);
      expect(find.text('Analysis History'), findsNothing);
    });

    testWidgets('should have consistent futuristic theme styling', (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(
        const MaterialApp(
          home: AnalysisHistoryPage(),
        ),
      );

      // assert - check theme consistency
      final titleText = tester.widget<Text>(find.text('Analysis History'));
      expect(titleText.style?.color, Colors.white);
      expect(titleText.style?.fontSize, 24);
      expect(titleText.style?.fontWeight, FontWeight.bold);

      final subtitleText = tester.widget<Text>(find.text('View your previous chart analyses'));
      expect(subtitleText.style?.color, Colors.white70);
      expect(subtitleText.style?.fontSize, 16);

      // Check for cyan icon color
      final icon = tester.widget<Icon>(find.byIcon(Icons.history_outlined));
      expect(icon.color, Colors.cyan);
      expect(icon.size, 80);
    });

    testWidgets('should maintain layout structure', (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(
        const MaterialApp(
          home: AnalysisHistoryPage(),
        ),
      );

      // assert - check layout structure
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(SafeArea), findsOneWidget);
      expect(find.byType(Padding), findsWidgets);
      expect(find.byType(Column), findsWidgets);
      expect(find.byType(Row), findsOneWidget);
      expect(find.byType(Expanded), findsWidgets);
    });
  });
}