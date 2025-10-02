import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_history_page.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/analysis_history_bloc/analysis_history_bloc.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';

@GenerateMocks([AnalysisHistoryBloc])
import 'analysis_history_page_test.mocks.dart';

void main() {
  late MockAnalysisHistoryBloc mockBloc;

  setUp(() {
    mockBloc = MockAnalysisHistoryBloc();
    when(mockBloc.state).thenReturn(const AnalysisHistoryInitial());
    when(mockBloc.stream).thenAnswer((_) => Stream.value(const AnalysisHistoryInitial()));
  });

  tearDown(() {
    mockBloc.close();
  });

  Widget createWidgetUnderTest() {
    return MaterialApp(
      navigatorKey: NavigatorService.navigatorKey,
      home: BlocProvider<AnalysisHistoryBloc>.value(
        value: mockBloc,
        child: const AnalysisHistoryPage(),
      ),
    );
  }

  group('AnalysisHistoryPage', () {
    testWidgets('should display analysis history page correctly',
        (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(createWidgetUnderTest());

      // assert
      expect(find.byType(AnalysisHistoryPage), findsOneWidget);
      expect(find.text('Analysis History'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);

      // Verify that LoadAnalysisHistoryEvent was dispatched on init
      verify(mockBloc.add(const LoadAnalysisHistoryEvent())).called(1);
    });

    testWidgets('should navigate back when back button is pressed',
        (WidgetTester tester) async {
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
                          builder: (_) => BlocProvider<AnalysisHistoryBloc>.value(
                            value: mockBloc,
                            child: const AnalysisHistoryPage(),
                          ),
                        ),
                      );
                    },
                    child: const Text('Go to Analysis History'),
                  ),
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
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);

      // act - tap back button
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // assert - should be back to home page
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Go to Analysis History'), findsOneWidget);
      expect(find.text('Analysis History'), findsNothing);
    });

    testWidgets('should maintain layout structure',
        (WidgetTester tester) async {
      // arrange & act
      await tester.pumpWidget(createWidgetUnderTest());

      // assert - check layout structure
      expect(find.byType(Scaffold), findsOneWidget);
    });
  });
}
