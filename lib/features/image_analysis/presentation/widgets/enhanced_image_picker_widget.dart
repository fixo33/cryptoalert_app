import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';

class EnhancedImagePickerWidget extends StatefulWidget {
  final Function(List<File>) onImagesSelected;
  final Function(double)? onUploadProgress;
  final int maxImages;
  final bool isUploading;
  final VoidCallback? onCancel;

  const EnhancedImagePickerWidget({
    super.key,
    required this.onImagesSelected,
    this.onUploadProgress,
    this.maxImages = 5,
    this.isUploading = false,
    this.onCancel,
  });

  @override
  State<EnhancedImagePickerWidget> createState() => _EnhancedImagePickerWidgetState();
}

class _EnhancedImagePickerWidgetState extends State<EnhancedImagePickerWidget> {
  final ImagePicker _picker = ImagePicker();
  List<File> _selectedImages = [];
  bool _isPermissionGranted = false;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final cameraPermission = await Permission.camera.status;
    final photosPermission = await Permission.photos.status;

    setState(() {
      _isPermissionGranted = cameraPermission.isGranted || photosPermission.isGranted;
    });
  }

  Future<void> _requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.photos,
    ].request();

    setState(() {
      _isPermissionGranted = statuses[Permission.camera]?.isGranted == true ||
          statuses[Permission.photos]?.isGranted == true;
    });
  }

  Future<void> _pickFromGallery() async {
    if (!_isPermissionGranted) {
      await _requestPermissions();
      if (!_isPermissionGranted) return;
    }

    try {
      final int remainingSlots = widget.maxImages - _selectedImages.length;
      if (remainingSlots <= 0) {
        _showMaxImagesMessage();
        return;
      }

      final List<XFile> pickedFiles = await _picker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFiles.isNotEmpty) {
        final List<File> newImages = pickedFiles
            .take(remainingSlots)
            .map((xFile) => File(xFile.path))
            .toList();

        setState(() {
          _selectedImages.addAll(newImages);
        });

        widget.onImagesSelected(_selectedImages);

        if (pickedFiles.length > remainingSlots) {
          _showLimitExceededMessage(remainingSlots);
        }
      }
    } catch (e) {
      _showErrorMessage('Error selecting images: ${e.toString()}');
    }
  }

  Future<void> _pickFromCamera() async {
    if (!_isPermissionGranted) {
      await _requestPermissions();
      if (!_isPermissionGranted) return;
    }

    if (_selectedImages.length >= widget.maxImages) {
      _showMaxImagesMessage();
      return;
    }

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        final File newImage = File(pickedFile.path);
        setState(() {
          _selectedImages.add(newImage);
        });

        widget.onImagesSelected(_selectedImages);
      }
    } catch (e) {
      _showErrorMessage('Error taking photo: ${e.toString()}');
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
    widget.onImagesSelected(_selectedImages);
  }

  void _showMaxImagesMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Maximum ${widget.maxImages} images allowed',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showLimitExceededMessage(int selectedCount) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Only $selectedCount images were selected due to limit',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.8),
            AppColors.primary.withValues(alpha: 0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.cloud_upload_outlined,
                color: AppColors.accent,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Select Images',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${_selectedImages.length}/${widget.maxImages}',
                style: TextStyle(
                  color: AppColors.accent,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Selection buttons
          Row(
            children: [
              Expanded(
                child: _buildSelectionButton(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  onTap: widget.isUploading ? null : _pickFromGallery,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSelectionButton(
                  icon: Icons.camera_alt_outlined,
                  label: 'Camera',
                  onTap: widget.isUploading ? null : _pickFromCamera,
                ),
              ),
            ],
          ),

          if (_selectedImages.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'Selected Images',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            _buildImagePreviewGrid(),
          ],

          if (!_isPermissionGranted) ...[
            const SizedBox(height: 16),
            _buildPermissionPrompt(),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectionButton({
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    final bool isEnabled = onTap != null && _isPermissionGranted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isEnabled
              ? AppColors.accent.withValues(alpha: 0.1)
              : Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isEnabled
                ? AppColors.accent.withValues(alpha: 0.3)
                : Colors.grey.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isEnabled ? AppColors.accent : Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isEnabled ? Colors.white : Colors.grey,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreviewGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.5,
      ),
      itemCount: _selectedImages.length,
      itemBuilder: (context, index) {
        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                _selectedImages[index],
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => _removeImage(index),
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPermissionPrompt() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_outlined,
            color: Colors.orange,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Camera and photo permissions are required',
              style: TextStyle(
                color: Colors.orange,
                fontSize: 12,
              ),
            ),
          ),
          TextButton(
            onPressed: _requestPermissions,
            child: Text(
              'Grant',
              style: TextStyle(
                color: AppColors.accent,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}