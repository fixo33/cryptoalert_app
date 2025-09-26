import 'package:flutter/material.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';

class LoadingSkeletonWidget extends StatefulWidget {
  final int imageCount;
  final bool showChartPreview;

  const LoadingSkeletonWidget({
    super.key,
    required this.imageCount,
    this.showChartPreview = true,
  });

  @override
  State<LoadingSkeletonWidget> createState() => _LoadingSkeletonWidgetState();
}

class _LoadingSkeletonWidgetState extends State<LoadingSkeletonWidget>
    with TickerProviderStateMixin {
  late AnimationController _shimmerController;
  late AnimationController _pulseController;
  late Animation<double> _shimmerAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
  }

  void _setupAnimations() {
    _shimmerController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 0.3,
      end: 0.6,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  void _startAnimations() {
    _shimmerController.repeat();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (widget.showChartPreview) ...[
          _buildChartPreviewSkeleton(),
          const SizedBox(height: 32),
        ],
        _buildProgressSkeleton(),
        const SizedBox(height: 24),
        _buildImageStatusSkeleton(),
      ],
    );
  }

  Widget _buildChartPreviewSkeleton() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.4),
            AppColors.primary.withValues(alpha: 0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildSkeletonContainer(
                width: 120,
                height: 16,
                borderRadius: 8,
              ),
              const Spacer(),
              _buildPulsingDot(),
            ],
          ),
          const SizedBox(height: 16),
          _buildChartSkeleton(),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSkeletonContainer(
                  height: 12,
                  borderRadius: 6,
                ),
              ),
              const SizedBox(width: 16),
              _buildSkeletonContainer(
                width: 60,
                height: 12,
                borderRadius: 6,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartSkeleton() {
    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(12, (index) {
          final height = 20.0 + (index % 4) * 25.0;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 1),
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    height: height,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          AppColors.accent.withValues(alpha: _pulseAnimation.value),
                          AppColors.accent.withValues(alpha: _pulseAnimation.value * 0.3),
                        ],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(2),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildProgressSkeleton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.6),
            AppColors.primary.withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _buildSkeletonContainer(
                width: 100,
                height: 14,
                borderRadius: 7,
              ),
              const Spacer(),
              _buildSkeletonContainer(
                width: 40,
                height: 14,
                borderRadius: 7,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildAnimatedProgressBar(),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildPulsingDot(size: 8),
              const SizedBox(width: 8),
              _buildSkeletonContainer(
                width: 80,
                height: 12,
                borderRadius: 6,
              ),
              const Spacer(),
              _buildSkeletonContainer(
                width: 60,
                height: 12,
                borderRadius: 6,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedProgressBar() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: Colors.white.withValues(alpha: 0.1),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
                Positioned(
                  left: _shimmerAnimation.value * MediaQuery.of(context).size.width * 0.3,
                  child: Container(
                    width: 100,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.accent.withValues(alpha: 0.0),
                          AppColors.accent.withValues(alpha: 0.4),
                          AppColors.accent.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageStatusSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSkeletonContainer(
          width: 140,
          height: 16,
          borderRadius: 8,
        ),
        const SizedBox(height: 16),
        ...List.generate(widget.imageCount, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.accent.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                _buildPulsingDot(size: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSkeletonContainer(
                        width: double.infinity,
                        height: 12,
                        borderRadius: 6,
                      ),
                      const SizedBox(height: 6),
                      _buildSkeletonContainer(
                        width: 150,
                        height: 10,
                        borderRadius: 5,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _buildSkeletonContainer(
                  width: 30,
                  height: 12,
                  borderRadius: 6,
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSkeletonContainer({
    double? width,
    required double height,
    required double borderRadius,
  }) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              stops: [
                (_shimmerAnimation.value - 0.5).clamp(0.0, 1.0),
                _shimmerAnimation.value.clamp(0.0, 1.0),
                (_shimmerAnimation.value + 0.5).clamp(0.0, 1.0),
              ],
              colors: [
                Colors.white.withValues(alpha: 0.05),
                Colors.white.withValues(alpha: 0.15),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPulsingDot({double size = 10}) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: _pulseAnimation.value),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: _pulseAnimation.value * 0.5),
                blurRadius: 4,
                spreadRadius: 1,
              ),
            ],
          ),
        );
      },
    );
  }
}