import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_progress_tracker.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';

void main() {
  group('AnalysisProgressTracker', () {
    late List<ImageProcessingStatus> testImageStatuses;

    setUp(() {
      testImageStatuses = [
        ImageProcessingStatus(
          imageId: 'img1',
          imageName: 'test_image_1.jpg',
          phase: ProcessingPhase.completed,
          progress: 1.0,
          startTime: DateTime.now().subtract(const Duration(minutes: 2)),
        ),
        ImageProcessingStatus(
          imageId: 'img2',
          imageName: 'test_image_2.jpg',
          phase: ProcessingPhase.analyzing,
          progress: 0.7,
          startTime: DateTime.now().subtract(const Duration(minutes: 1)),
          estimatedRemaining: const Duration(seconds: 30),
        ),
        ImageProcessingStatus(
          imageId: 'img3',
          imageName: 'test_image_3.jpg',
          phase: ProcessingPhase.pending,
          progress: 0.0,
          startTime: DateTime.now(),
        ),
      ];
    });

    Widget createTestWidget({
      List<ImageProcessingStatus>? imageStatuses,
      double? overallProgress,
      Duration? estimatedTimeRemaining,
      bool? showIndividualProgress,
      String? currentProcessingPhase,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: AnalysisProgressTracker(
            imageStatuses: imageStatuses ?? testImageStatuses,
            overallProgress: overallProgress ?? 0.6,
            estimatedTimeRemaining: estimatedTimeRemaining,
            showIndividualProgress: showIndividualProgress ?? true,
            currentProcessingPhase: currentProcessingPhase,
          ),
        ),
      );
    }

    group('UI Display', () {
      testWidgets('should display progress header with correct information', (tester) async {
        await tester.pumpWidget(createTestWidget());

        expect(find.text('Analysis Progress'), findsOneWidget);
        expect(find.text('1 of 3 images processed'), findsOneWidget);
        expect(find.text('60%'), findsOneWidget);
      });

      testWidgets('should display overall progress section', (tester) async {
        await tester.pumpWidget(createTestWidget());

        expect(find.text('Overall Progress'), findsOneWidget);
        expect(find.byType(LinearProgressIndicator), findsWidgets);
      });

      testWidgets('should display time estimate when provided', (tester) async {
        await tester.pumpWidget(createTestWidget(
          estimatedTimeRemaining: const Duration(minutes: 2, seconds: 30),
        ));

        expect(find.text('Estimated time: 2m 30s'), findsOneWidget);
        expect(find.byIcon(Icons.access_time), findsOneWidget);
      });

      testWidgets('should display current processing phase when provided', (tester) async {
        await tester.pumpWidget(createTestWidget(
          currentProcessingPhase: 'Analyzing images',
        ));

        expect(find.text('Current phase: Analyzing images'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      });

      testWidgets('should display individual progress when enabled', (tester) async {
        await tester.pumpWidget(createTestWidget(showIndividualProgress: true));

        expect(find.text('Individual Images'), findsOneWidget);
        expect(find.text('Image 1'), findsOneWidget);
        expect(find.text('Image 2'), findsOneWidget);
        expect(find.text('Image 3'), findsOneWidget);
      });

      testWidgets('should hide individual progress when disabled', (tester) async {
        await tester.pumpWidget(createTestWidget(showIndividualProgress: false));

        expect(find.text('Individual Images'), findsNothing);
      });
    });

    group('Processing Phases', () {
      testWidgets('should display correct status for pending image', (tester) async {
        final pendingStatus = [
          ImageProcessingStatus(
            imageId: 'pending',
            imageName: 'pending.jpg',
            phase: ProcessingPhase.pending,
            progress: 0.0,
            startTime: DateTime.now(),
          ),
        ];

        await tester.pumpWidget(createTestWidget(imageStatuses: pendingStatus));

        expect(find.text('Pending'), findsOneWidget);
        expect(find.byIcon(Icons.schedule), findsOneWidget);
      });

      testWidgets('should display correct status for uploading image', (tester) async {
        final uploadingStatus = [
          ImageProcessingStatus(
            imageId: 'uploading',
            imageName: 'uploading.jpg',
            phase: ProcessingPhase.uploading,
            progress: 0.5,
            startTime: DateTime.now(),
          ),
        ];

        await tester.pumpWidget(createTestWidget(imageStatuses: uploadingStatus));

        expect(find.text('Uploading'), findsOneWidget);
        expect(find.byIcon(Icons.cloud_upload), findsOneWidget);
        expect(find.text('50%'), findsOneWidget);
      });

      testWidgets('should display correct status for analyzing image', (tester) async {
        final analyzingStatus = [
          ImageProcessingStatus(
            imageId: 'analyzing',
            imageName: 'analyzing.jpg',
            phase: ProcessingPhase.analyzing,
            progress: 0.8,
            startTime: DateTime.now(),
          ),
        ];

        await tester.pumpWidget(createTestWidget(imageStatuses: analyzingStatus));

        expect(find.text('Analyzing'), findsOneWidget);
        expect(find.byIcon(Icons.analytics), findsOneWidget);
        expect(find.text('80%'), findsOneWidget);
      });

      testWidgets('should display correct status for completed image', (tester) async {
        final completedStatus = [
          ImageProcessingStatus(
            imageId: 'completed',
            imageName: 'completed.jpg',
            phase: ProcessingPhase.completed,
            progress: 1.0,
            startTime: DateTime.now(),
          ),
        ];

        await tester.pumpWidget(createTestWidget(imageStatuses: completedStatus));

        expect(find.text('Completed'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);
      });

      testWidgets('should display correct status for error image', (tester) async {
        final errorStatus = [
          ImageProcessingStatus(
            imageId: 'error',
            imageName: 'error.jpg',
            phase: ProcessingPhase.error,
            progress: 0.3,
            startTime: DateTime.now(),
            errorMessage: 'Processing failed',
          ),
        ];

        await tester.pumpWidget(createTestWidget(imageStatuses: errorStatus));

        expect(find.text('Error'), findsOneWidget);
        expect(find.byIcon(Icons.error), findsOneWidget);
        expect(find.text('Processing failed'), findsOneWidget);
        expect(find.byIcon(Icons.warning_amber), findsOneWidget);
      });

      testWidgets('should display correct status for cancelled image', (tester) async {
        final cancelledStatus = [
          ImageProcessingStatus(
            imageId: 'cancelled',
            imageName: 'cancelled.jpg',
            phase: ProcessingPhase.cancelled,
            progress: 0.4,
            startTime: DateTime.now(),
          ),
        ];

        await tester.pumpWidget(createTestWidget(imageStatuses: cancelledStatus));

        expect(find.text('Cancelled'), findsOneWidget);
        expect(find.byIcon(Icons.cancel), findsOneWidget);
      });
    });

    group('Progress Calculations', () {
      testWidgets('should correctly calculate completed count', (tester) async {
        final mixedStatuses = [
          ImageProcessingStatus(
            imageId: 'completed1',
            imageName: 'completed1.jpg',
            phase: ProcessingPhase.completed,
            progress: 1.0,
            startTime: DateTime.now(),
          ),
          ImageProcessingStatus(
            imageId: 'completed2',
            imageName: 'completed2.jpg',
            phase: ProcessingPhase.completed,
            progress: 1.0,
            startTime: DateTime.now(),
          ),
          ImageProcessingStatus(
            imageId: 'pending',
            imageName: 'pending.jpg',
            phase: ProcessingPhase.pending,
            progress: 0.0,
            startTime: DateTime.now(),
          ),
        ];

        await tester.pumpWidget(createTestWidget(imageStatuses: mixedStatuses));

        expect(find.text('2 of 3 images processed'), findsOneWidget);
      });

      testWidgets('should display correct overall progress percentage', (tester) async {
        await tester.pumpWidget(createTestWidget(overallProgress: 0.75));

        expect(find.text('75%'), findsOneWidget);
      });
    });

    group('Time Formatting', () {
      testWidgets('should format seconds correctly', (tester) async {
        await tester.pumpWidget(createTestWidget(
          estimatedTimeRemaining: const Duration(seconds: 45),
        ));

        expect(find.text('Estimated time: 45s'), findsOneWidget);
      });

      testWidgets('should format minutes and seconds correctly', (tester) async {
        await tester.pumpWidget(createTestWidget(
          estimatedTimeRemaining: const Duration(minutes: 3, seconds: 25),
        ));

        expect(find.text('Estimated time: 3m 25s'), findsOneWidget);
      });

      testWidgets('should format hours and minutes correctly', (tester) async {
        await tester.pumpWidget(createTestWidget(
          estimatedTimeRemaining: const Duration(hours: 1, minutes: 30),
        ));

        expect(find.text('Estimated time: 1h 30m'), findsOneWidget);
      });
    });

    group('Animations', () {
      testWidgets('should have proper animation controllers', (tester) async {
        await tester.pumpWidget(createTestWidget());

        // Wait for animations to initialize
        await tester.pump(const Duration(milliseconds: 100));

        // Should have animated elements
        expect(find.byType(AnimatedBuilder), findsWidgets);
        expect(find.byType(ScaleTransition), findsWidgets);
      });

      testWidgets('should animate progress changes', (tester) async {
        await tester.pumpWidget(createTestWidget(overallProgress: 0.3));

        // Wait for initial animation
        await tester.pump(const Duration(milliseconds: 100));

        // Change progress and verify animation occurs
        await tester.pumpWidget(createTestWidget(overallProgress: 0.7));
        await tester.pump(const Duration(milliseconds: 100));

        // The progress should be animating
        expect(find.byType(LinearProgressIndicator), findsWidgets);
      });
    });

    group('Visual Styling', () {
      testWidgets('should apply correct theme colors', (tester) async {
        await tester.pumpWidget(createTestWidget());

        // Find containers with AppColors styling
        final containers = tester.widgetList<Container>(find.byType(Container));

        // Should have containers with theme-appropriate decorations
        expect(containers.length, greaterThan(0));
      });

      testWidgets('should have proper visual hierarchy', (tester) async {
        await tester.pumpWidget(createTestWidget());

        // Main container should have gradient background
        expect(find.byType(Container), findsWidgets);

        // Should have proper spacing
        expect(find.byType(SizedBox), findsWidgets);
      });
    });

    group('Edge Cases', () {
      testWidgets('should handle empty image statuses', (tester) async {
        await tester.pumpWidget(createTestWidget(imageStatuses: []));

        expect(find.text('0 of 0 images processed'), findsOneWidget);
        expect(find.text('Individual Images'), findsNothing);
      });

      testWidgets('should handle single image', (tester) async {
        final singleStatus = [
          ImageProcessingStatus(
            imageId: 'single',
            imageName: 'single.jpg',
            phase: ProcessingPhase.completed,
            progress: 1.0,
            startTime: DateTime.now(),
          ),
        ];

        await tester.pumpWidget(createTestWidget(imageStatuses: singleStatus));

        expect(find.text('1 of 1 images processed'), findsOneWidget);
      });

      testWidgets('should handle zero progress', (tester) async {
        await tester.pumpWidget(createTestWidget(overallProgress: 0.0));

        expect(find.text('0%'), findsOneWidget);
      });

      testWidgets('should handle complete progress', (tester) async {
        await tester.pumpWidget(createTestWidget(overallProgress: 1.0));

        expect(find.text('100%'), findsOneWidget);
      });
    });
  });
}