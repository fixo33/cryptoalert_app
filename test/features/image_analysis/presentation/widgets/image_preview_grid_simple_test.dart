import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/image_preview_grid.dart';

void main() {
  group('ImagePreviewGrid Basic Tests', () {
    late List<File> testImages;
    late Function(List<File>) onImagesChanged;
    late List<File> changedImages;

    setUp(() {
      testImages = [
        File('test_image_1.jpg'),
        File('test_image_2.png'),
      ];

      changedImages = [];
      onImagesChanged = (images) {
        changedImages = images;
      };
    });

    Widget createTestWidget({
      List<File>? images,
      Function(List<File>)? onChanged,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: ImagePreviewGrid(
            images: images ?? testImages,
            onImagesChanged: onChanged ?? onImagesChanged,
          ),
        ),
      );
    }

    testWidgets('should not render when images list is empty', (tester) async {
      await tester.pumpWidget(createTestWidget(images: []));

      expect(find.byType(ImagePreviewGrid), findsOneWidget);
      expect(find.text('Selected Images'), findsNothing);
    });

    testWidgets('should display header with counter when images present', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Selected Images'), findsOneWidget);
      expect(find.text('2/5'), findsOneWidget);
    });

    testWidgets('should display correct number of remove buttons', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.close), findsNWidgets(2));
    });

    testWidgets('should call onImagesChanged when remove button is tapped', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Tap the first remove button
      await tester.tap(find.byIcon(Icons.close).first);
      await tester.pump();

      // Should have called onImagesChanged with 1 image (one removed)
      expect(changedImages.length, 1);
    });

    testWidgets('should hide counter when showCounter is false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImagePreviewGrid(
              images: testImages,
              onImagesChanged: onImagesChanged,
              showCounter: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Selected Images'), findsOneWidget);
      expect(find.text('2/5'), findsNothing);
    });

    testWidgets('should show reorder indicators when enabled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImagePreviewGrid(
              images: testImages,
              onImagesChanged: onImagesChanged,
              allowReordering: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.drag_indicator), findsNWidgets(2));
    });

    testWidgets('should hide reorder indicators when disabled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ImagePreviewGrid(
              images: testImages,
              onImagesChanged: onImagesChanged,
              allowReordering: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.drag_indicator), findsNothing);
    });
  });
}