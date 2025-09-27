import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_history_page.dart';

void main() {
  group('AnalysisHistoryPage', () {
    testWidgets('should display analysis history page correctly',
        (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(
        const MaterialApp(
          home: AnalysisHistoryPage(),
        ),
      );

      // assert
      expect(find.byType(AnalysisHistoryPage), findsOneWidget);
    });

    testWidgets('should navigate back when back button is pressed',
        (WidgetTester tester) async {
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
      expect(find.byType(AnalysisHistoryPage), findsOneWidget);

      // act - tap back button
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // assert - should be back to original page
      expect(find.text('Go to Analysis History'), findsOneWidget);
      expect(find.byType(AnalysisHistoryPage), findsNothing);
    });

    testWidgets('should maintain layout structure',
        (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(
        const MaterialApp(
          home: AnalysisHistoryPage(),
        ),
      );

      // assert - check layout structure
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}
