import 'package:flutter/material.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';

enum ProcessingPhase {
  pending,
  uploading,
  analyzing,
  completed,
  error,
  cancelled,
}

class ImageProcessingStatus {
  final String imageId;
  final String imageName;
  final ProcessingPhase phase;
  final double progress; // 0.0 to 1.0 for this specific image
  final String? errorMessage;
  final DateTime startTime;
  final Duration? estimatedRemaining;

  const ImageProcessingStatus({
    required this.imageId,
    required this.imageName,
    required this.phase,
    required this.progress,
    this.errorMessage,
    required this.startTime,
    this.estimatedRemaining,
  });

  ImageProcessingStatus copyWith({
    String? imageId,
    String? imageName,
    ProcessingPhase? phase,
    double? progress,
    String? errorMessage,
    DateTime? startTime,
    Duration? estimatedRemaining,
  }) {
    return ImageProcessingStatus(
      imageId: imageId ?? this.imageId,
      imageName: imageName ?? this.imageName,
      phase: phase ?? this.phase,
      progress: progress ?? this.progress,
      errorMessage: errorMessage ?? this.errorMessage,
      startTime: startTime ?? this.startTime,
      estimatedRemaining: estimatedRemaining ?? this.estimatedRemaining,
    );
  }
}

class AnalysisProgressTracker extends StatefulWidget {
  final List<ImageProcessingStatus> imageStatuses;
  final double overallProgress;
  final Duration? estimatedTimeRemaining;
  final bool showIndividualProgress;
  final String? currentProcessingPhase;

  const AnalysisProgressTracker({
    super.key,
    required this.imageStatuses,
    required this.overallProgress,
    this.estimatedTimeRemaining,
    this.showIndividualProgress = true,
    this.currentProcessingPhase,
  });

  @override
  State<AnalysisProgressTracker> createState() => _AnalysisProgressTrackerState();
}

class _AnalysisProgressTrackerState extends State<AnalysisProgressTracker>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late Animation<double> _progressAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: widget.overallProgress,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _progressController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(AnalysisProgressTracker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.overallProgress != widget.overallProgress) {
      _progressAnimation = Tween<double>(
        begin: oldWidget.overallProgress,
        end: widget.overallProgress,
      ).animate(CurvedAnimation(
        parent: _progressController,
        curve: Curves.easeInOut,
      ));
      _progressController.reset();
      _progressController.forward();
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.8),
            AppColors.primary.withValues(alpha: 0.5),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildOverallProgress(),
          if (widget.estimatedTimeRemaining != null) ...[
            const SizedBox(height: 12),
            _buildTimeEstimate(),
          ],
          if (widget.currentProcessingPhase != null) ...[
            const SizedBox(height: 12),
            _buildCurrentPhase(),
          ],
          if (widget.showIndividualProgress && widget.imageStatuses.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildIndividualProgress(),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final completedCount = widget.imageStatuses.where((status) =>
        status.phase == ProcessingPhase.completed).length;
    final totalCount = widget.imageStatuses.length;

    return Row(
      children: [
        ScaleTransition(
          scale: _pulseAnimation,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  AppColors.accent.withValues(alpha: 0.3),
                  AppColors.accent.withValues(alpha: 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.analytics_outlined,
              color: AppColors.accent,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Analysis Progress',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$completedCount of $totalCount images processed',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.accent.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Text(
            '${(widget.overallProgress * 100).toInt()}%',
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOverallProgress() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overall Progress',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: _progressAnimation,
          builder: (context, child) {
            return Container(
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: Colors.white.withValues(alpha: 0.1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: _progressAnimation.value,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTimeEstimate() {
    return Row(
      children: [
        Icon(
          Icons.access_time,
          color: Colors.white.withValues(alpha: 0.7),
          size: 16,
        ),
        const SizedBox(width: 6),
        Text(
          'Estimated time: ${_formatDuration(widget.estimatedTimeRemaining!)}',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentPhase() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Current phase: ${widget.currentProcessingPhase}',
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndividualProgress() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Individual Images',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        ...widget.imageStatuses.asMap().entries.map((entry) {
          final index = entry.key;
          final status = entry.value;
          return _buildImageStatusItem(status, index + 1);
        }),
      ],
    );
  }

  Widget _buildImageStatusItem(ImageProcessingStatus status, int imageNumber) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (status.phase) {
      case ProcessingPhase.pending:
        statusColor = Colors.grey;
        statusIcon = Icons.schedule;
        statusText = 'Pending';
        break;
      case ProcessingPhase.uploading:
        statusColor = Colors.blue;
        statusIcon = Icons.cloud_upload;
        statusText = 'Uploading';
        break;
      case ProcessingPhase.analyzing:
        statusColor = AppColors.accent;
        statusIcon = Icons.analytics;
        statusText = 'Analyzing';
        break;
      case ProcessingPhase.completed:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusText = 'Completed';
        break;
      case ProcessingPhase.error:
        statusColor = Colors.red;
        statusIcon = Icons.error;
        statusText = 'Error';
        break;
      case ProcessingPhase.cancelled:
        statusColor = Colors.orange;
        statusIcon = Icons.cancel;
        statusText = 'Cancelled';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  statusIcon,
                  color: statusColor,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Image $imageNumber',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            statusText,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (status.imageName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        status.imageName,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (status.phase == ProcessingPhase.uploading ||
                  status.phase == ProcessingPhase.analyzing ||
                  status.phase == ProcessingPhase.completed)
                Text(
                  '${(status.progress * 100).toInt()}%',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          if (status.phase == ProcessingPhase.uploading ||
              status.phase == ProcessingPhase.analyzing) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: status.progress,
                backgroundColor: Colors.white.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                minHeight: 4,
              ),
            ),
          ],
          if (status.errorMessage != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: Colors.red.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber,
                    color: Colors.red,
                    size: 14,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      status.errorMessage!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (status.estimatedRemaining != null &&
              (status.phase == ProcessingPhase.uploading ||
               status.phase == ProcessingPhase.analyzing)) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.timer_outlined,
                  color: Colors.white.withValues(alpha: 0.6),
                  size: 12,
                ),
                const SizedBox(width: 4),
                Text(
                  '${_formatDuration(status.estimatedRemaining!)} remaining',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds;

    if (totalSeconds < 60) {
      return '${totalSeconds}s';
    } else if (totalSeconds < 3600) {
      final minutes = totalSeconds ~/ 60;
      final seconds = totalSeconds % 60;
      return '${minutes}m ${seconds}s';
    } else {
      final hours = totalSeconds ~/ 3600;
      final minutes = (totalSeconds % 3600) ~/ 60;
      return '${hours}h ${minutes}m';
    }
  }
}