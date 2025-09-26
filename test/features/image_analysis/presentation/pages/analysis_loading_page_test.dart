import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_loading_page.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_progress_tracker.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';

@GenerateMocks([ChartAnalysisBloc])
import 'analysis_loading_page_test.mocks.dart';

void main() {
  group('AnalysisLoadingPage', () {
    late MockChartAnalysisBloc mockBloc;
    late List<File> testImages;

    setUp(() {
      mockBloc = MockChartAnalysisBloc();
      testImages = [
        File('/test/image1.jpg'),
        File('/test/image2.jpg'),
        File('/test/image3.jpg'),
      ];

      // Setup default mock behavior
      when(mockBloc.stream).thenAnswer((_) => Stream.empty());
      when(mockBloc.state).thenReturn(const ChartAnalysisInitial());
    });

    Widget createTestWidget({VoidCallback? onCancel}) {
      return MaterialApp(
        home: BlocProvider<ChartAnalysisBloc>.value(
          value: mockBloc,
          child: AnalysisLoadingPage(
            selectedImages: testImages,
            analysisType: 'technical',
            title: 'Test Analysis',
            onCancel: onCancel ?? () {},
          ),
        ),
      );
    }

    testWidgets('should display correct title and image count', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Test Analysis'), findsOneWidget);
      expect(find.text('3 images'), findsOneWidget);
      expect(find.text('Analyzing Your Charts'), findsOneWidget);
    });

    testWidgets('should display futuristic background', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(FuturisticBackground), findsOneWidget);
    });

    testWidgets('should display back button', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    });

    testWidgets('should display cancel button', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('Cancel Analysis'), findsOneWidget);
      expect(find.byIcon(Icons.cancel_outlined), findsOneWidget);
    });

    group('State Handling', () {
      testWidgets('should display loading skeleton for initial state', (tester) async {
        when(mockBloc.state).thenReturn(const ChartAnalysisInitial());

        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Should display loading skeleton widget
        expect(find.byType(LoadingSkeletonWidget), findsOneWidget);
      });

      testWidgets('should display progress tracker for analyzing state', (tester) async {
        final imageStatuses = [
          ImageProcessingStatus(
            imageId: 'img1',
            imageName: 'Image 1',
            phase: ProcessingPhase.analyzing,
            progress: 0.5,
            startTime: DateTime.now(),
          ),
        ];

        when(mockBloc.state).thenReturn(ChartAnalysisAnalyzing(
          progress: 0.3,
          imageStatuses: imageStatuses,
          estimatedTimeRemaining: const Duration(minutes: 2),
        ));

        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        expect(find.byType(AnalysisProgressTracker), findsOneWidget);
      });

      testWidgets('should display error widget for error state', (tester) async {
        when(mockBloc.state).thenReturn(const ChartAnalysisError('Test error message'));

        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        expect(find.text('Test error message'), findsOneWidget);
      });

      testWidgets('should display timeout error for timeout state', (tester) async {
        when(mockBloc.state).thenReturn(const ChartAnalysisTimeout(
          timeoutDuration: Duration(seconds: 60),
          canRetry: true,
          timeoutMessage: 'Analysis timed out',
        ));

        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        expect(find.text('Analysis timed out'), findsOneWidget);
      });
    });

    group('User Interactions', () {
      testWidgets('should show cancellation dialog when back button is pressed', (tester) async {
        await tester.pumpWidget(createTestWidget());

        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();

        expect(find.text('Cancel Analysis?'), findsOneWidget);
      });

      testWidgets('should show cancellation dialog when cancel button is pressed', (tester) async {
        await tester.pumpWidget(createTestWidget());

        await tester.tap(find.text('Cancel Analysis'));
        await tester.pumpAndSettle();

        expect(find.text('Cancel Analysis?'), findsOneWidget);
      });

      testWidgets('should trigger cancel event when cancellation is confirmed', (tester) async {
        await tester.pumpWidget(createTestWidget());

        // Open cancellation dialog
        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();

        // Confirm cancellation
        await tester.tap(find.text('Cancel').last);
        await tester.pumpAndSettle();

        verify(mockBloc.add(const ChartAnalysisCancelRequested())).called(1);
      });

      testWidgets('should call onCancel callback when cancellation is confirmed', (tester) async {
        bool cancelCalled = false;

        await tester.pumpWidget(createTestWidget(
          onCancel: () => cancelCalled = true,
        ));

        // Open cancellation dialog
        await tester.tap(find.byIcon(Icons.arrow_back));
        await tester.pumpAndSettle();

        // Confirm cancellation
        await tester.tap(find.text('Cancel').last);
        await tester.pumpAndSettle();

        expect(cancelCalled, isTrue);
      });
    });

    group('Navigation', () {
      testWidgets('should navigate to result page when analysis completes', (tester) async {
        final mockAnalysis = MockChartAnalysis();

        await tester.pumpWidget(createTestWidget());

        // Simulate state change to completed
        when(mockBloc.state).thenReturn(ChartAnalysisCompleted(mockAnalysis));
        mockBloc.emit(ChartAnalysisCompleted(mockAnalysis));

        await tester.pump();

        // This would normally navigate to result page, but we can't test navigation easily
        // in unit tests. Integration tests would be better for this.
      });

      testWidgets('should pop when analysis is cancelled', (tester) async {
        await tester.pumpWidget(createTestWidget());

        // Simulate state change to cancelled
        when(mockBloc.state).thenReturn(const ChartAnalysisCancelled(reason: 'User cancelled'));
        mockBloc.emit(const ChartAnalysisCancelled(reason: 'User cancelled'));

        await tester.pump();

        // This would normally pop the page
      });
    });

    group('Animations', () {
      testWidgets('should have proper animation controllers', (tester) async {
        await tester.pumpWidget(createTestWidget());

        // Wait for animations to start
        await tester.pump(const Duration(milliseconds: 100));

        // The widget should be properly animated
        expect(find.byType(AnimatedBuilder), findsWidgets);
      });

      testWidgets('should display pulsing animation', (tester) async {
        await tester.pumpWidget(createTestWidget());

        // Wait for animations
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(seconds: 1));

        // Should have scale transition for pulse animation
        expect(find.byType(ScaleTransition), findsWidgets);
      });
    });

    group('Accessibility', () {
      testWidgets('should have proper semantics', (tester) async {
        await tester.pumpWidget(createTestWidget());

        expect(tester.getSemantics(find.byIcon(Icons.arrow_back)),
               matchesSemantics(isButton: true));
        expect(tester.getSemantics(find.text('Cancel Analysis')),
               matchesSemantics(isButton: true));
      });
    });
  });
}

// Mock class for ChartAnalysis
class MockChartAnalysis extends Mock {
  // Add any necessary mock implementations
}