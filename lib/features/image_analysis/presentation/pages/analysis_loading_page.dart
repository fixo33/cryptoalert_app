import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_progress_tracker.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/loading_skeleton_widget.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_error_widget.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/cancellation_dialog.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';

class AnalysisLoadingPage extends StatefulWidget {
  final List<File> selectedImages;
  final String analysisType;
  final String title;
  final VoidCallback onCancel;

  const AnalysisLoadingPage({
    super.key,
    required this.selectedImages,
    required this.analysisType,
    required this.title,
    required this.onCancel,
  });

  @override
  State<AnalysisLoadingPage> createState() => _AnalysisLoadingPageState();
}

class _AnalysisLoadingPageState extends State<AnalysisLoadingPage>
    with TickerProviderStateMixin {
  late AnimationController _mainAnimationController;
  late AnimationController _pulseController;
  late Animation<double> _fadeInAnimation;
  late Animation<double> _slideUpAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
  }

  void _setupAnimations() {
    _mainAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _fadeInAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _mainAnimationController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    _slideUpAnimation = Tween<double>(
      begin: 0.3,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _mainAnimationController,
      curve: const Interval(0.2, 0.8, curve: Curves.easeOutCubic),
    ));

    _pulseAnimation = Tween<double>(
      begin: 0.9,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  void _startAnimations() {
    _mainAnimationController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _mainAnimationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _showCancelDialog() async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const CancellationDialog(),
    );

    if (shouldCancel == true) {
      context.read<ChartAnalysisBloc>().add(const ChartAnalysisCancelRequested());
      widget.onCancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FuturisticBackground(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _mainAnimationController,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, MediaQuery.of(context).size.height * _slideUpAnimation.value),
                child: Opacity(
                  opacity: _fadeInAnimation.value,
                  child: Column(
                    children: [
                      _buildHeader(),
                      Expanded(
                        child: BlocConsumer<ChartAnalysisBloc, ChartAnalysisState>(
                          listener: (context, state) {
                            if (state is ChartAnalysisCompleted) {
                              Navigator.pushReplacementNamed(
                                context,
                                '/analysis_result',
                                arguments: state.analysis,
                              );
                            } else if (state is ChartAnalysisError) {
                              // Error will be handled by the UI builder
                            } else if (state is ChartAnalysisCancelled) {
                              NavigatorService.goBack();
                            }
                          },
                          builder: (context, state) {
                            return SingleChildScrollView(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  const SizedBox(height: 24),
                                  _buildAnalysisHeader(),
                                  const SizedBox(height: 32),
                                  _buildMainContent(state),
                                  const SizedBox(height: 24),
                                  _buildActionButtons(state),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: _showCancelDialog,
          ),
          Expanded(
            child: Text(
              widget.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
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
              '${widget.selectedImages.length} images',
              style: const TextStyle(
                color: AppColors.accent,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisHeader() {
    return ScaleTransition(
      scale: _pulseAnimation,
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  AppColors.accent.withValues(alpha: 0.3),
                  AppColors.accent.withValues(alpha: 0.1),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.7, 1.0],
              ),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.analytics_outlined,
              size: 40,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Analyzing Your Charts',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Processing ${widget.selectedImages.length} chart${widget.selectedImages.length != 1 ? 's' : ''} with advanced AI analysis',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(ChartAnalysisState state) {
    if (state is ChartAnalysisAnalyzing) {
      return AnalysisProgressTracker(
        imageStatuses: state.imageStatuses,
        overallProgress: state.progress,
        estimatedTimeRemaining: state.estimatedTimeRemaining,
        showIndividualProgress: true,
      );
    } else if (state is ChartAnalysisAdShowing) {
      // Show loading indicator while ad is being displayed
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.cyanAccent),
            ),
            const SizedBox(height: 24),
            Text(
              'Loading ad...',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Please watch the ad to continue with your analysis',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    } else if (state is ChartAnalysisError) {
      return AnalysisErrorWidget(
        errorMessage: state.message,
        onRetry: () {
          context.read<ChartAnalysisBloc>().add(StartAnalysisEvent(
            title: widget.title,
            imageUrls: widget.selectedImages.map((file) => file.path).toList(),
            analysisType: widget.analysisType,
            context: context,
          ));
        },
        onCancel: widget.onCancel,
      );
    } else if (state is ChartAnalysisTimeout) {
      return AnalysisErrorWidget(
        errorMessage: state.timeoutMessage,
        isTimeout: true,
        timeoutDuration: state.timeoutDuration,
        canRetry: state.canRetry,
        onRetry: state.canRetry ? () {
          context.read<ChartAnalysisBloc>().add(StartAnalysisEvent(
            title: widget.title,
            imageUrls: widget.selectedImages.map((file) => file.path).toList(),
            analysisType: widget.analysisType,
            context: context,
          ));
        } : null,
        onCancel: widget.onCancel,
      );
    } else {
      // Default loading state with skeleton
      return LoadingSkeletonWidget(
        imageCount: widget.selectedImages.length,
      );
    }
  }

  Widget _buildActionButtons(ChartAnalysisState state) {
    if (state is ChartAnalysisError || state is ChartAnalysisTimeout) {
      return const SizedBox.shrink(); // Error widget handles its own buttons
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ElevatedButton(
        onPressed: _showCancelDialog,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.withValues(alpha: 0.1),
          foregroundColor: Colors.red,
          side: BorderSide(
            color: Colors.red.withValues(alpha: 0.3),
            width: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cancel_outlined, size: 20),
            SizedBox(width: 8),
            Text(
              'Cancel Analysis',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}