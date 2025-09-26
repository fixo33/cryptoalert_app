import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';

void main() {
  group('UploadProgressIndicator Widget Tests', () {
    late List<File> testImages;
    late List<UploadProgress> testUploadProgress;

    setUp(() {
      testImages = [
        File('test_image_1.jpg'),
        File('test_image_2.png'),
        File('test_image_3.webp'),
      ];

      testUploadProgress = [
        const UploadProgress(
          imageId: 'image1',
          progress: 0.5,
          status: UploadStatus.uploading,
          uploadSpeed: 1024 * 100, // 100 KB/s
        ),
        const UploadProgress(
          imageId: 'image2',
          progress: 1.0,
          status: UploadStatus.completed,
        ),
        const UploadProgress(
          imageId: 'image3',
          progress: 0.0,
          status: UploadStatus.pending,
        ),
      ];
    });

    Widget createTestWidget({
      List<File>? images,
      List<UploadProgress>? uploadProgress,
      bool isUploading = true,
      double overallProgress = 0.5,
      VoidCallback? onCancel,
      String? errorMessage,
      int? totalUploadSpeed,
      int? estimatedTimeRemaining,
    }) {
      return ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, child) {
          return MaterialApp(
            theme: ThemeData.dark(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: UploadProgressIndicator(
                  images: images ?? testImages,
                  uploadProgress: uploadProgress ?? testUploadProgress,
                  isUploading: isUploading,
                  overallProgress: overallProgress,
                  onCancel: onCancel,
                  errorMessage: errorMessage,
                  totalUploadSpeed: totalUploadSpeed,
                  estimatedTimeRemaining: estimatedTimeRemaining,
                ),
              ),
            ),
          );
        },
      );
    }

    testWidgets('should not render when not uploading and no progress', (tester) async {
      await tester.pumpWidget(createTestWidget(
        isUploading: false,
        uploadProgress: [],
      ));

      expect(find.byType(UploadProgressIndicator), findsOneWidget);
      expect(find.text('Uploading Images...'), findsNothing);
    });

    testWidgets('should display upload header correctly when uploading', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300)); // Allow animations

      expect(find.text('Uploading Images...'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);
    });

    testWidgets('should display completed header when upload is done', (tester) async {
      await tester.pumpWidget(createTestWidget(isUploading: false));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Upload Complete'), findsOneWidget);
    });

    testWidgets('should show overall progress with correct percentage', (tester) async {
      await tester.pumpWidget(createTestWidget(overallProgress: 0.75));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Overall Progress'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsAtLeastNWidgets(1));
    });

    testWidgets('should display individual image progress items', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Individual Images'), findsOneWidget);
      expect(find.text('Image 1'), findsOneWidget);
      expect(find.text('Image 2'), findsOneWidget);
      expect(find.text('Image 3'), findsOneWidget);
    });

    testWidgets('should show correct status icons for different upload states', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Should have different status icons
      expect(find.byIcon(Icons.upload), findsOneWidget); // uploading
      expect(find.byIcon(Icons.check_circle), findsOneWidget); // completed
      expect(find.byIcon(Icons.schedule), findsOneWidget); // pending
    });

    testWidgets('should display error status correctly', (tester) async {
      final errorProgress = [
        const UploadProgress(
          imageId: 'error_image',
          progress: 0.3,
          status: UploadStatus.error,
          errorMessage: 'Upload failed: Network error',
        ),
      ];

      await tester.pumpWidget(createTestWidget(uploadProgress: errorProgress));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.error), findsOneWidget);
      expect(find.text('Upload failed: Network error'), findsOneWidget);
    });

    testWidgets('should show cancel button when onCancel is provided and uploading', (tester) async {
      bool cancelCalled = false;
      void onCancel() {
        cancelCalled = true;
      }

      await tester.pumpWidget(createTestWidget(onCancel: onCancel));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.close), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      expect(cancelCalled, true);
    });

    testWidgets('should not show cancel button when not uploading', (tester) async {
      await tester.pumpWidget(createTestWidget(
        isUploading: false,
        onCancel: () {},
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.close), findsNothing);
    });

    testWidgets('should display upload speed when provided', (tester) async {
      await tester.pumpWidget(createTestWidget(
        totalUploadSpeed: 1024 * 500, // 500 KB/s
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('500.0 KB/s'), findsOneWidget);
    });

    testWidgets('should display estimated time remaining when provided', (tester) async {
      await tester.pumpWidget(createTestWidget(
        estimatedTimeRemaining: 125, // 2 minutes 5 seconds
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('2m 5s remaining'), findsOneWidget);
    });

    testWidgets('should format time correctly for different durations', (tester) async {
      // Test different time formats
      await tester.pumpWidget(createTestWidget(
        estimatedTimeRemaining: 45, // Under 1 minute
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('45s remaining'), findsOneWidget);
    });

    testWidgets('should display error message when provided', (tester) async {
      await tester.pumpWidget(createTestWidget(
        errorMessage: 'Network connection lost',
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Network connection lost'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('should show progress percentages for individual items', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Check for percentage displays on individual items
      expect(find.text('50%'), findsWidgets); // For the uploading item (0.5 progress) - appears in overall and individual
      expect(find.text('100%'), findsOneWidget); // For the completed item
    });

    testWidgets('should handle cancelled status correctly', (tester) async {
      final cancelledProgress = [
        const UploadProgress(
          imageId: 'cancelled_image',
          progress: 0.4,
          status: UploadStatus.cancelled,
        ),
      ];

      await tester.pumpWidget(createTestWidget(uploadProgress: cancelledProgress));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byIcon(Icons.cancel), findsOneWidget);
    });

    testWidgets('should apply consistent theme styling', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify main container is present
      expect(find.byType(Container), findsAtLeastNWidgets(1));

      // Verify gradient and styling elements are present
      expect(find.byType(LinearProgressIndicator), findsAtLeastNWidgets(1));
      expect(find.byType(SlideTransition), findsOneWidget);
    });

    testWidgets('should animate when upload state changes', (tester) async {
      // Start with not uploading
      await tester.pumpWidget(createTestWidget(isUploading: false));
      await tester.pump();

      // Should find SlideTransition for animations
      expect(find.byType(SlideTransition), findsOneWidget);

      // Change to uploading state
      await tester.pumpWidget(createTestWidget(isUploading: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150)); // Partial animation

      // Animation should be running
      expect(find.byType(SlideTransition), findsOneWidget);
    });

    testWidgets('should handle empty upload progress list', (tester) async {
      await tester.pumpWidget(createTestWidget(uploadProgress: []));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Individual Images'), findsNothing);
    });

    testWidgets('should format speed for different byte ranges', (tester) async {
      // Test MB/s format
      await tester.pumpWidget(createTestWidget(
        totalUploadSpeed: 1024 * 1024 * 2, // 2 MB/s
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('2.0 MB/s'), findsOneWidget);
    });

    group('UploadProgress class tests', () {
      test('should create UploadProgress correctly', () {
        const progress = UploadProgress(
          imageId: 'test',
          progress: 0.5,
          status: UploadStatus.uploading,
          uploadSpeed: 1024,
          remainingTime: 30,
        );

        expect(progress.imageId, 'test');
        expect(progress.progress, 0.5);
        expect(progress.status, UploadStatus.uploading);
        expect(progress.uploadSpeed, 1024);
        expect(progress.remainingTime, 30);
      });

      test('should copyWith correctly', () {
        const original = UploadProgress(
          imageId: 'test',
          progress: 0.5,
          status: UploadStatus.uploading,
        );

        final updated = original.copyWith(
          progress: 1.0,
          status: UploadStatus.completed,
        );

        expect(updated.imageId, 'test'); // unchanged
        expect(updated.progress, 1.0); // changed
        expect(updated.status, UploadStatus.completed); // changed
      });
    });
  });
}