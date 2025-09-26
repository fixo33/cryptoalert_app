import 'dart:io';
import 'package:flutter/material.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';

enum UploadStatus { pending, uploading, completed, error, cancelled }

class UploadProgress {
  final String imageId;
  final double progress; // 0.0 to 1.0
  final UploadStatus status;
  final String? errorMessage;
  final int? uploadSpeed; // bytes per second
  final int? remainingTime; // seconds

  const UploadProgress({
    required this.imageId,
    required this.progress,
    required this.status,
    this.errorMessage,
    this.uploadSpeed,
    this.remainingTime,
  });

  UploadProgress copyWith({
    String? imageId,
    double? progress,
    UploadStatus? status,
    String? errorMessage,
    int? uploadSpeed,
    int? remainingTime,
  }) {
    return UploadProgress(
      imageId: imageId ?? this.imageId,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      uploadSpeed: uploadSpeed ?? this.uploadSpeed,
      remainingTime: remainingTime ?? this.remainingTime,
    );
  }
}

class UploadProgressIndicator extends StatefulWidget {
  final List<File> images;
  final List<UploadProgress> uploadProgress;
  final bool isUploading;
  final double overallProgress;
  final VoidCallback? onCancel;
  final String? errorMessage;
  final int? totalUploadSpeed;
  final int? estimatedTimeRemaining;

  const UploadProgressIndicator({
    super.key,
    required this.images,
    required this.uploadProgress,
    required this.isUploading,
    required this.overallProgress,
    this.onCancel,
    this.errorMessage,
    this.totalUploadSpeed,
    this.estimatedTimeRemaining,
  });

  @override
  State<UploadProgressIndicator> createState() => _UploadProgressIndicatorState();
}

class _UploadProgressIndicatorState extends State<UploadProgressIndicator>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _pulseController;
  late Animation<double> _slideAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    if (widget.isUploading) {
      _slideController.forward();
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(UploadProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isUploading && !oldWidget.isUploading) {
      _slideController.forward();
      _pulseController.repeat(reverse: true);
    } else if (!widget.isUploading && oldWidget.isUploading) {
      _slideController.reverse();
      _pulseController.stop();
    }
  }

  @override
  void dispose() {
    _slideController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isUploading && widget.uploadProgress.isEmpty) {
      return const SizedBox.shrink();
    }

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(_slideAnimation),
      child: Container(
        margin: const EdgeInsets.all(16.0),
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary.withValues(alpha: 0.9),
              AppColors.primary.withValues(alpha: 0.7),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildOverallProgress(),
            const SizedBox(height: 16),
            _buildIndividualProgress(),
            if (widget.errorMessage != null) ...[
              const SizedBox(height: 12),
              _buildErrorMessage(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        ScaleTransition(
          scale: _pulseAnimation,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.3),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const Icon(
              Icons.cloud_upload_outlined,
              color: Colors.white,
              size: 14,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isUploading ? 'Uploading Images...' : 'Upload Complete',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (widget.estimatedTimeRemaining != null && widget.isUploading)
                Text(
                  _formatTime(widget.estimatedTimeRemaining!),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
            ],
          ),
        ),
        if (widget.totalUploadSpeed != null && widget.isUploading)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _formatSpeed(widget.totalUploadSpeed!),
              style: const TextStyle(
                color: AppColors.accent,
                fontSize: 10,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        if (widget.onCancel != null && widget.isUploading) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: widget.onCancel,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.red.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: const Icon(
                Icons.close,
                color: Colors.red,
                size: 16,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOverallProgress() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Overall Progress',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${(widget.overallProgress * 100).toInt()}%',
              style: const TextStyle(
                color: AppColors.accent,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: widget.overallProgress,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildIndividualProgress() {
    if (widget.uploadProgress.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Individual Images',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        ...widget.uploadProgress.map((progress) => _buildImageProgressItem(progress)),
      ],
    );
  }

  Widget _buildImageProgressItem(UploadProgress progress) {
    Color statusColor;
    IconData statusIcon;

    switch (progress.status) {
      case UploadStatus.pending:
        statusColor = Colors.grey;
        statusIcon = Icons.schedule;
        break;
      case UploadStatus.uploading:
        statusColor = AppColors.accent;
        statusIcon = Icons.upload;
        break;
      case UploadStatus.completed:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case UploadStatus.error:
        statusColor = Colors.red;
        statusIcon = Icons.error;
        break;
      case UploadStatus.cancelled:
        statusColor = Colors.orange;
        statusIcon = Icons.cancel;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            statusIcon,
            color: statusColor,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Image ${widget.uploadProgress.indexOf(progress) + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (progress.status == UploadStatus.uploading ||
                    progress.status == UploadStatus.completed) ...[
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress.progress,
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                      minHeight: 3,
                    ),
                  ),
                ],
                if (progress.errorMessage != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    progress.errorMessage!,
                    style: TextStyle(
                      color: Colors.red.withValues(alpha: 0.8),
                      fontSize: 10,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (progress.status == UploadStatus.uploading ||
              progress.status == UploadStatus.completed)
            Text(
              '${(progress.progress * 100).toInt()}%',
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.errorMessage!,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    if (seconds < 60) {
      return '${seconds}s remaining';
    } else if (seconds < 3600) {
      final minutes = seconds ~/ 60;
      final remainingSeconds = seconds % 60;
      return '${minutes}m ${remainingSeconds}s remaining';
    } else {
      final hours = seconds ~/ 3600;
      final minutes = (seconds % 3600) ~/ 60;
      return '${hours}h ${minutes}m remaining';
    }
  }

  String _formatSpeed(int bytesPerSecond) {
    if (bytesPerSecond < 1024) {
      return '${bytesPerSecond} B/s';
    } else if (bytesPerSecond < 1024 * 1024) {
      final kb = (bytesPerSecond / 1024).toStringAsFixed(1);
      return '${kb} KB/s';
    } else {
      final mb = (bytesPerSecond / (1024 * 1024)).toStringAsFixed(1);
      return '${mb} MB/s';
    }
  }
}