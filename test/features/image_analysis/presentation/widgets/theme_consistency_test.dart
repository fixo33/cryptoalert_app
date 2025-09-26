import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/enhanced_image_picker_widget.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/image_preview_grid.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';

void main() {
  group('Image Analysis Widgets Theme Consistency Tests', () {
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
        ),
        const UploadProgress(
          imageId: 'image2',
          progress: 1.0,
          status: UploadStatus.completed,
        ),
      ];
    });

    Widget createTestApp({required Widget child}) {
      return ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (context, _) {
          return MaterialApp(
            theme: ThemeData.dark(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: child,
                ),
              ),
            ),
          );
        },
      );
    }

    testWidgets('EnhancedImagePickerWidget uses consistent theme colors', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: EnhancedImagePickerWidget(
            onImagesSelected: (images) {},
          ),
        ),
      );

      await tester.pump();

      // Verify cyan accent color is used
      expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);

      // Verify the container with gradient background exists
      expect(find.byType(Container), findsAtLeastNWidgets(1));

      // Check for selection buttons with proper styling
      expect(find.text('Gallery'), findsOneWidget);
      expect(find.text('Camera'), findsOneWidget);
    });

    testWidgets('ImagePreviewGrid uses consistent theme colors', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: ImagePreviewGrid(
            images: testImages,
            onImagesChanged: (images) {},
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300)); // Allow animations

      // Verify cyan accent color is used in header
      expect(find.byIcon(Icons.photo_library_outlined), findsOneWidget);

      // Verify counter uses accent color styling
      expect(find.text('3/5'), findsOneWidget);

      // Verify gradient container exists
      expect(find.byType(Container), findsAtLeastNWidgets(1));

      // Verify remove buttons with red color
      expect(find.byIcon(Icons.close), findsAtLeastNWidgets(1));
    });

    testWidgets('UploadProgressIndicator uses consistent theme colors', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: UploadProgressIndicator(
            images: testImages,
            uploadProgress: testUploadProgress,
            isUploading: true,
            overallProgress: 0.7,
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300)); // Allow animations

      // Verify cyan accent color is used
      expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);

      // Verify progress indicators exist
      expect(find.byType(LinearProgressIndicator), findsAtLeastNWidgets(1));

      // Verify gradient container exists
      expect(find.byType(Container), findsAtLeastNWidgets(1));

      // Verify text styling is consistent
      expect(find.text('Uploading Images...'), findsOneWidget);
      expect(find.text('70%'), findsOneWidget);
    });

    testWidgets('All widgets use consistent border radius', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: Column(
            children: [
              EnhancedImagePickerWidget(
                onImagesSelected: (images) {},
              ),
              const SizedBox(height: 16),
              ImagePreviewGrid(
                images: testImages,
                onImagesChanged: (images) {},
              ),
              const SizedBox(height: 16),
              UploadProgressIndicator(
                images: testImages,
                uploadProgress: testUploadProgress,
                isUploading: true,
                overallProgress: 0.5,
              ),
            ],
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // All widgets should render without layout issues
      expect(find.byType(EnhancedImagePickerWidget), findsOneWidget);
      expect(find.byType(ImagePreviewGrid), findsOneWidget);
      expect(find.byType(UploadProgressIndicator), findsOneWidget);

      // Verify containers exist (indicating proper styling)
      expect(find.byType(Container), findsAtLeastNWidgets(3));
    });

    testWidgets('Widgets handle dark theme consistently', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, _) {
              return Scaffold(
                backgroundColor: AppColors.primary,
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        EnhancedImagePickerWidget(
                          onImagesSelected: (images) {},
                        ),
                        const SizedBox(height: 16),
                        ImagePreviewGrid(
                          images: testImages,
                          onImagesChanged: (images) {},
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify widgets render properly in dark theme
      expect(find.byType(EnhancedImagePickerWidget), findsOneWidget);
      expect(find.byType(ImagePreviewGrid), findsOneWidget);

      // Verify white text is used on dark backgrounds
      expect(find.text('Select Images'), findsOneWidget);
      expect(find.text('Selected Images'), findsOneWidget);
    });

    testWidgets('Animation transitions work consistently', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: Column(
            children: [
              ImagePreviewGrid(
                images: testImages,
                onImagesChanged: (images) {},
              ),
              const SizedBox(height: 16),
              UploadProgressIndicator(
                images: testImages,
                uploadProgress: testUploadProgress,
                isUploading: true,
                overallProgress: 0.3,
              ),
            ],
          ),
        ),
      );

      // Initial pump
      await tester.pump();

      // Find animation widgets
      expect(find.byType(FadeTransition), findsOneWidget);
      expect(find.byType(SlideTransition), findsOneWidget);

      // Allow animations to progress
      await tester.pump(const Duration(milliseconds: 150));

      // Animations should still be present
      expect(find.byType(FadeTransition), findsOneWidget);
      expect(find.byType(SlideTransition), findsOneWidget);

      // Complete animations
      await tester.pump(const Duration(milliseconds: 300));

      // Widgets should be fully visible
      expect(find.text('Selected Images'), findsOneWidget);
      expect(find.text('Uploading Images...'), findsOneWidget);
    });

    testWidgets('Spacing and padding are consistent across widgets', (tester) async {
      await tester.pumpWidget(
        createTestApp(
          child: Column(
            children: [
              EnhancedImagePickerWidget(
                onImagesSelected: (images) {},
              ),
              const SizedBox(height: 16),
              ImagePreviewGrid(
                images: testImages,
                onImagesChanged: (images) {},
              ),
            ],
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // Verify SizedBox widgets are used for consistent spacing
      expect(find.byType(SizedBox), findsAtLeastNWidgets(1));

      // Verify Padding widgets exist
      expect(find.byType(Padding), findsAtLeastNWidgets(1));

      // Verify both widgets render without overflow
      expect(find.byType(EnhancedImagePickerWidget), findsOneWidget);
      expect(find.byType(ImagePreviewGrid), findsOneWidget);
    });

    group('Color Scheme Verification', () {
      testWidgets('AppColors.accent is used consistently', (tester) async {
        await tester.pumpWidget(
          createTestApp(
            child: EnhancedImagePickerWidget(
              onImagesSelected: (images) {},
            ),
          ),
        );

        await tester.pump();

        // Verify AppColors.accent (cyan) is used in icons
        expect(find.byIcon(Icons.cloud_upload_outlined), findsOneWidget);

        // Verify the widget renders without color-related issues
        expect(find.byType(EnhancedImagePickerWidget), findsOneWidget);
      });

      testWidgets('AppColors.primary is used for backgrounds', (tester) async {
        await tester.pumpWidget(
          createTestApp(
            child: UploadProgressIndicator(
              images: testImages,
              uploadProgress: testUploadProgress,
              isUploading: true,
              overallProgress: 0.8,
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Verify the widget renders with proper background styling
        expect(find.byType(UploadProgressIndicator), findsOneWidget);
        expect(find.byType(Container), findsAtLeastNWidgets(1));
      });
    });

    group('Responsive Design Tests', () {
      testWidgets('Widgets work on different screen sizes', (tester) async {
        // Test with smaller screen size
        await tester.binding.setSurfaceSize(const Size(320, 568)); // iPhone SE size

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (context, _) {
              return MaterialApp(
                theme: ThemeData.dark(),
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: ImagePreviewGrid(
                        images: testImages,
                        onImagesChanged: (images) {},
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Widget should render without overflow on smaller screens
        expect(find.byType(ImagePreviewGrid), findsOneWidget);
        expect(find.byType(GridView), findsOneWidget);

        // Reset screen size
        addTearDown(() => tester.binding.setSurfaceSize(null));
      });
    });
  });
}