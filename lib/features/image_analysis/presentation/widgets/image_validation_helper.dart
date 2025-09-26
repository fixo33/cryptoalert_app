import 'dart:io';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class ImageValidationHelper {
  static const int maxSizePerImage = 10 * 1024 * 1024; // 10MB
  static const int maxImages = 5;
  static const List<String> supportedFormats = [
    'image/jpeg',
    'image/jpg',
    'image/png',
    'image/webp'
  ];

  static const Map<String, String> formatExtensions = {
    'image/jpeg': '.jpg',
    'image/jpg': '.jpg',
    'image/png': '.png',
    'image/webp': '.webp',
  };

  /// Validates a single image file
  static Future<ImageValidationResult> validateImage(File imageFile) async {
    try {
      // Check if file exists
      if (!await imageFile.exists()) {
        return ImageValidationResult.error('Image file does not exist');
      }

      // Check file size
      final int fileSize = await imageFile.length();
      if (fileSize > maxSizePerImage) {
        final double sizeMB = fileSize / (1024 * 1024);
        return ImageValidationResult.error(
          'Image size ${sizeMB.toStringAsFixed(1)}MB exceeds 10MB limit'
        );
      }

      if (fileSize == 0) {
        return ImageValidationResult.error('Image file is empty');
      }

      // Check file format by reading header bytes
      final Uint8List bytes = await imageFile.readAsBytes();
      final String? mimeType = _getMimeTypeFromBytes(bytes);

      if (mimeType == null || !supportedFormats.contains(mimeType)) {
        return ImageValidationResult.error(
          'Unsupported format. Use JPG, PNG, or WebP'
        );
      }

      // Check if it's actually a valid image by trying to decode dimensions
      try {
        final ImageValidationResult dimensionsResult = await _validateImageDimensions(bytes);
        if (!dimensionsResult.isValid) {
          return dimensionsResult;
        }
      } catch (e) {
        return ImageValidationResult.error('Invalid or corrupted image file');
      }

      return ImageValidationResult.success();

    } catch (e) {
      return ImageValidationResult.error('Error validating image: ${e.toString()}');
    }
  }

  /// Validates multiple images at once
  static Future<ImageValidationResult> validateImages(List<File> images) async {
    if (images.isEmpty) {
      return ImageValidationResult.error('At least one image is required');
    }

    if (images.length > maxImages) {
      return ImageValidationResult.error('Maximum $maxImages images allowed');
    }

    int totalSize = 0;

    for (int i = 0; i < images.length; i++) {
      final result = await validateImage(images[i]);
      if (!result.isValid) {
        return ImageValidationResult.error('Image ${i + 1}: ${result.errorMessage}');
      }

      totalSize += await images[i].length();
    }

    // Check total size (50MB total limit)
    const int maxTotalSize = 50 * 1024 * 1024;
    if (totalSize > maxTotalSize) {
      final double totalSizeMB = totalSize / (1024 * 1024);
      return ImageValidationResult.error(
        'Total size ${totalSizeMB.toStringAsFixed(1)}MB exceeds 50MB limit'
      );
    }

    return ImageValidationResult.success();
  }

  /// Gets MIME type from file bytes by checking file headers
  static String? _getMimeTypeFromBytes(Uint8List bytes) {
    if (bytes.length < 4) return null;

    // PNG signature
    if (bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47) {
      return 'image/png';
    }

    // JPEG signature
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return 'image/jpeg';
    }

    // WebP signature
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 && bytes[1] == 0x49 && bytes[2] == 0x46 && bytes[3] == 0x46 &&
        bytes[8] == 0x57 && bytes[9] == 0x45 && bytes[10] == 0x42 && bytes[11] == 0x50) {
      return 'image/webp';
    }

    return null;
  }

  /// Validates image dimensions and basic integrity
  static Future<ImageValidationResult> _validateImageDimensions(Uint8List bytes) async {
    try {
      // Basic validation - if we can read the bytes without error,
      // and the file has proper headers, it's likely valid
      if (bytes.length < 100) {
        return ImageValidationResult.error('Image file too small to be valid');
      }

      // Additional checks could be added here for specific dimension limits
      // For now, we'll consider it valid if we got this far
      return ImageValidationResult.success();

    } catch (e) {
      return ImageValidationResult.error('Unable to read image dimensions');
    }
  }

  /// Formats file size for display
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  /// Gets formatted file info for display
  static Future<String> getImageInfo(File imageFile) async {
    try {
      final int size = await imageFile.length();
      final String sizeStr = formatFileSize(size);
      final String name = imageFile.path.split('/').last;
      return '$name • $sizeStr';
    } catch (e) {
      return 'Unknown';
    }
  }
}

class ImageValidationResult {
  final bool isValid;
  final String? errorMessage;

  const ImageValidationResult._({
    required this.isValid,
    this.errorMessage,
  });

  factory ImageValidationResult.success() {
    return const ImageValidationResult._(isValid: true);
  }

  factory ImageValidationResult.error(String message) {
    return ImageValidationResult._(
      isValid: false,
      errorMessage: message,
    );
  }
}