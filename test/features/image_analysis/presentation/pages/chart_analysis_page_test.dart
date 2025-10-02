import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/chart_analysis_page.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';

@GenerateMocks([ChartAnalysisBloc])
import 'chart_analysis_page_test.mocks.dart';

void main() {
  late MockChartAnalysisBloc mockBloc;

  setUp(() {
    mockBloc = MockChartAnalysisBloc();
    when(mockBloc.state).thenReturn(ChartAnalysisInitial());
    when(mockBloc.stream).thenAnswer((_) => Stream.value(ChartAnalysisInitial()));
  });

  tearDown(() {
    mockBloc.close();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      navigatorKey: NavigatorService.navigatorKey,
      home: BlocProvider<ChartAnalysisBloc>.value(
        value: mockBloc,
        child: const ChartAnalysisPage(),
      ),
    );
  }

  group('ChartAnalysisPage', () {
    testWidgets('should display chart analysis page correctly', (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(createWidgetUnderTest());

      // assert
      expect(find.text('Chart Analysis'), findsOneWidget);
      expect(find.byIcon(Icons.analytics_outlined), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.byIcon(Icons.history), findsOneWidget);

      // Verify that CheckQuotaEvent was dispatched on init
      verify(mockBloc.add(const CheckQuotaEvent())).called(1);
    });

    testWidgets('should navigate back when back button is pressed', (WidgetTester tester) async {
      // arrange
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: NavigatorService.navigatorKey,
          home: Builder(
            builder: (context) {
              return Scaffold(
                appBar: AppBar(title: const Text('Home')),
                body: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider<ChartAnalysisBloc>.value(
                            value: mockBloc,
                            child: const ChartAnalysisPage(),
                          ),
                        ),
                      );
                    },
                    child: const Text('Go to Chart Analysis'),
                  ),
                ),
              );
            },
          ),
        ),
      );

      // act - navigate to chart analysis page
      await tester.tap(find.text('Go to Chart Analysis'));
      await tester.pumpAndSettle();

      // verify we're on the chart analysis page
      expect(find.text('Chart Analysis'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);

      // act - tap back button
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // assert - should be back to home page
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Go to Chart Analysis'), findsOneWidget);
      expect(find.text('Chart Analysis'), findsNothing);
    });

    testWidgets('should have consistent theme styling', (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(createWidgetUnderTest());

      // assert - check for futuristic background
      expect(find.byType(Scaffold), findsOneWidget);

      // Check for white text color (futuristic theme)
      final titleText = tester.widget<Text>(find.text('Chart Analysis'));
      expect(titleText.style?.color, Colors.white);
      expect(titleText.style?.fontSize, 24);
      expect(titleText.style?.fontWeight, FontWeight.bold);
    });

    testWidgets('should be responsive to different screen sizes', (WidgetTester tester) async {
      // arrange - set a specific screen size
      await tester.binding.setSurfaceSize(const Size(600, 800));

      // act
      await tester.pumpWidget(createWidgetUnderTest());

      // assert
      expect(find.text('Chart Analysis'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);

      // Clean up
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('should navigate to analysis history when history button is pressed', (WidgetTester tester) async {
      // arrange
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: NavigatorService.navigatorKey,
          routes: {
            '/': (context) => BlocProvider<ChartAnalysisBloc>.value(
              value: mockBloc,
              child: const ChartAnalysisPage(),
            ),
            '/analysis_history': (context) => Scaffold(
              appBar: AppBar(title: const Text('Analysis History')),
              body: const Center(child: Text('History Page')),
            ),
          },
        ),
      );

      // act - tap history button
      await tester.tap(find.byIcon(Icons.history));
      await tester.pumpAndSettle();

      // assert - should be on history page
      expect(find.text('Analysis History'), findsOneWidget);
      expect(find.text('History Page'), findsOneWidget);
    });
  });
}