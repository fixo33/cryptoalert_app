import 'package:flutter/material.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';
import 'package:tradevigil/shared/presentation/widgets/authenticated_image.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_share_widget.dart';
import 'package:intl/intl.dart';

class AnalysisHistoryCard extends StatelessWidget {
  final ChartAnalysis analysis;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const AnalysisHistoryCard({
    super.key,
    required this.analysis,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final card = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.blendedOverlay,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.accent.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Analysis thumbnail
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.accent.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: analysis.imageUrls.isNotEmpty
                      ? AuthenticatedImage(
                          imageUrl: analysis.imageUrls.first,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(8),
                          errorWidget: const Icon(
                            Icons.image,
                            color: AppColors.accent,
                            size: 30,
                          ),
                          loadingWidget: const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accent,
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      : const Icon(
                          Icons.image,
                          color: AppColors.accent,
                          size: 30,
                        ),
                ),
                const SizedBox(width: 12),

                // Analysis info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              analysis.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (analysis.isFavorite)
                            const Icon(
                              Icons.favorite,
                              color: AppColors.accent,
                              size: 16,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM dd, yyyy • HH:mm')
                            .format(analysis.createdAt),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _buildTypeChip(analysis.analysisType),
                          const SizedBox(width: 8),
                          _buildStatusChip(analysis.status),
                        ],
                      ),
                    ],
                  ),
                ),

                // More options
                IconButton(
                  onPressed: () => _showOptionsMenu(context),
                  icon: const Icon(
                    Icons.more_vert,
                    color: Colors.white70,
                    size: 20,
                  ),
                ),
              ],
            ),
            if (analysis.metadata != null) ...[
              const SizedBox(height: 12),
              _buildMetadataRow(),
            ],
            if (analysis.analysisResult?.summary.isNotEmpty == true) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  analysis.analysisResult!.summary,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ),
    );
    // NOTE: InkWell is now closed and assigned to 'card' variable

    // Only enable swipe-to-delete if onDelete callback is provided
    if (onDelete == null) {
      return card;
    }

    return Dismissible(
      key: Key(analysis.id ?? ''),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
          size: 32,
        ),
      ),
      confirmDismiss: (direction) async {
        if (analysis.id == null) return false;
        // Confirm deletion with the user
        onDelete!();
        return false; // Prevent automatic dismissal
      },
      onDismissed: (direction) => onDelete!(),
      child: card,
    );
  }

  Widget _buildTypeChip(ChartAnalysisType type) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.accent.withOpacity(0.5),
          width: 0.5,
        ),
      ),
      child: Text(
        type.displayName,
        style: const TextStyle(
          color: AppColors.accent,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildStatusChip(AnalysisStatus status) {
    Color color;
    switch (status) {
      case AnalysisStatus.completed:
        color = Colors.green;
        break;
      case AnalysisStatus.inProgress:
      case AnalysisStatus.pending:
        color = Colors.orange;
        break;
      case AnalysisStatus.failed:
        color = Colors.red;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: color.withOpacity(0.5),
          width: 0.5,
        ),
      ),
      child: Text(
        status.displayName,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildMetadataRow() {
    final metadata = analysis.metadata!;
    return Row(
      children: [
        _buildMetadataItem(
          icon: Icons.timer,
          label: '${(metadata.processingTimeMs / 1000).toStringAsFixed(1)}s',
        ),
        const SizedBox(width: 16),
        _buildMetadataItem(
          icon: Icons.image,
          label: '${analysis.imageUrls.length}',
        ),
        const SizedBox(width: 16),
        _buildMetadataItem(
          icon: Icons.data_usage,
          label: '${metadata.quotaConsumed}',
        ),
      ],
    );
  }

  Widget _buildMetadataItem({
    required IconData icon,
    required String label,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: Colors.white54,
          size: 14,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.primary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.visibility, color: Colors.white),
              title: const Text(
                'View Details',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                onTap();
              },
            ),
            ListTile(
              leading: const Icon(Icons.share, color: Colors.white),
              title: const Text(
                'Share Analysis',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _shareAnalysis(context);
              },
            ),
            if (onDelete != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text(
                  'Delete',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  onDelete!();
                },
              ),
          ],
        ),
      ),
    );
  }

  void _shareAnalysis(BuildContext context) {
    // Only share if analysis has results and is completed
    if (analysis.analysisResult == null ||
        analysis.status != AnalysisStatus.completed) {
      // Show message that analysis cannot be shared yet
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot share incomplete analysis'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // Use the same share widget used in other parts of the app
    AnalysisShareWidget.showShareDialog(
      context,
      analysis: analysis,
    );
  }
}
