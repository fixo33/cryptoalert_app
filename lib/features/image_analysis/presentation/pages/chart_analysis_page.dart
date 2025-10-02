import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/enhanced_image_picker_widget.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/image_preview_grid.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/upload_progress_indicator.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_loading_page.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';

class ChartAnalysisPage extends StatefulWidget {
  const ChartAnalysisPage({super.key});

  @override
  State<ChartAnalysisPage> createState() => _ChartAnalysisPageState();
}

class _ChartAnalysisPageState extends State<ChartAnalysisPage> {
  List<File> _selectedImages = [];
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    // Check quota when page loads
    context.read<ChartAnalysisBloc>().add(const CheckQuotaEvent());
  }

  void _onImagesSelected(List<File> images) {
    setState(() {
      _selectedImages = images;
    });
    context.read<ChartAnalysisBloc>().add(ImagesSelectedEvent(images));
  }

  void _onImagesChanged(List<File> images) {
    setState(() {
      _selectedImages = images;
    });
    context.read<ChartAnalysisBloc>().add(ImagesSelectedEvent(images));
  }

  void _startAnalysis() {
    if (_selectedImages.isNotEmpty) {
      // Navigate to the AnalysisLoadingPage
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => AnalysisLoadingPage(
            selectedImages: _selectedImages,
            analysisType: 'technical',
            title: 'Chart Analysis',
            onCancel: () {
              NavigatorService.goBack();
            },
          ),
        ),
      );

      // Start the analysis process
      context.read<ChartAnalysisBloc>().add(StartAnalysisEvent(
            title: 'Chart Analysis',
            imageUrls: _selectedImages.map((image) => image.path).toList(),
            analysisType: 'technical',
            notes: 'User uploaded ${_selectedImages.length} chart images',
            context: context,
          ));
    }
  }

  void _cancelUpload() {
    context.read<ChartAnalysisBloc>().add(const ImageUploadCancelledEvent());
    setState(() {
      _isUploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FuturisticBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => NavigatorService.goBack(),
                      tooltip: 'Back',
                    ),
                    const Text(
                      'Chart Analysis',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.history, color: AppColors.accent),
                      onPressed: () =>
                          Navigator.pushNamed(context, '/analysis_history'),
                      tooltip: 'Analysis History',
                    ),
                  ],
                ),
              ),

              // Main Content
              Expanded(
                child: BlocConsumer<ChartAnalysisBloc, ChartAnalysisState>(
                  listener: (context, state) {
                    if (state is ChartAnalysisUploadCompleted) {
                      setState(() {
                        _isUploading = false;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Images uploaded successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } else if (state is ChartAnalysisError) {
                      setState(() {
                        _isUploading = false;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: ${state.message}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } else if (state is ChartAnalysisUploadCancelled) {
                      setState(() {
                        _isUploading = false;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Upload cancelled'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    } else if (state is ChartAnalysisCompleted) {
                      setState(() {
                        _isUploading = false;
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Analysis completed successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  builder: (context, state) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Image Picker Widget
                          EnhancedImagePickerWidget(
                            onImagesSelected: _onImagesSelected,
                            isUploading: _isUploading,
                            selectedImages: _selectedImages,
                          ),

                          const SizedBox(height: 16),

                          // Image Preview Grid
                          if (_selectedImages.isNotEmpty)
                            ImagePreviewGrid(
                              images: _selectedImages,
                              onImagesChanged: _onImagesChanged,
                            ),

                          const SizedBox(height: 16),

                          // Upload Progress Indicator
                          if (state is ChartAnalysisUploading)
                            UploadProgressIndicator(
                              images: _selectedImages,
                              uploadProgress: state.imageProgress,
                              isUploading: true,
                              overallProgress: state.overallProgress,
                              onCancel: _cancelUpload,
                            ),

                          const SizedBox(height: 24),

                          // Analysis Button
                          if (_selectedImages.isNotEmpty && !_isUploading)
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: _startAnalysis,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.accent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.analytics_outlined,
                                      color: Colors.black,
                                      size: 24,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Start Analysis (${_selectedImages.length} image${_selectedImages.length != 1 ? 's' : ''})',
                                      style: const TextStyle(
                                        color: Colors.black,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          // Loading State
                          if (state is ChartAnalysisLoading && !_isUploading)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Column(
                                  children: [
                                    CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          AppColors.accent),
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'Processing your analysis...',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                          // Quota Information
                          if (state is ChartAnalysisQuotaChecked)
                            Container(
                              margin: const EdgeInsets.only(top: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      AppColors.accent.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline,
                                    color: AppColors.accent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      state.quota.isUnlimited
                                          ? 'You have unlimited analyses'
                                          : 'You have ${state.quota.remainingQuota} ${state.quota.remainingQuota == 1 ? 'analysis' : 'analyses'} remaining today',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Quota Exceeded Warning
                          if (state is ChartAnalysisQuotaExceeded)
                            Container(
                              margin: const EdgeInsets.only(top: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.red.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.warning_outlined,
                                    color: Colors.red,
                                    size: 20,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Daily analysis quota exceeded. Please try again tomorrow or upgrade your plan.',
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          // Empty State
                          if (_selectedImages.isEmpty &&
                              state is! ChartAnalysisLoading)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32.0),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.analytics_outlined,
                                      size: 80,
                                      color: AppColors.accent,
                                    ),
                                    SizedBox(height: 16),
                                    Text(
                                      'Upload Chart Images',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Select up to 5 chart images for technical analysis',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 16,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
