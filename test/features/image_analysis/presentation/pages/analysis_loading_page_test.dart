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

    Widget createTestWidget() {
      return MaterialApp(
        home: BlocProvider<ChartAnalysisBloc>.value(
          value: mockBloc,
          child: AnalysisLoadingPage(
            selectedImages: testImages,
            analysisType: 'technical',
            title: 'Test Analysis',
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

    testWidgets('should not display back button', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // Back button removed - cancel not supported
      expect(find.byIcon(Icons.arrow_back), findsNothing);
    });

    testWidgets('should not display cancel button', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // Cancel button removed - cancel not supported
      expect(find.text('Cancel Analysis'), findsNothing);
      expect(find.byIcon(Icons.cancel_outlined), findsNothing);
    });

    group('State Handling', () {
      testWidgets('should display correct widgets for initial state', (tester) async {
        when(mockBloc.state).thenReturn(const ChartAnalysisInitial());

        await tester.pumpWidget(createTestWidget());
        await tester.pump();

        // Should display initial loading state
        expect(find.byType(AnalysisLoadingPage), findsOneWidget);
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
      testWidgets('should have proper page structure', (tester) async {
        await tester.pumpWidget(createTestWidget());

        // Verify main components are present
        expect(find.byType(Scaffold), findsOneWidget);
        expect(find.byType(FuturisticBackground), findsOneWidget);
      });
    });
  });
}
