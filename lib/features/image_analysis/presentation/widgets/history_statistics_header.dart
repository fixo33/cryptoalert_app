import 'package:flutter/material.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/analysis_status.dart';
import 'package:intl/intl.dart';

class HistoryStatisticsHeader extends StatelessWidget {
  final List<ChartAnalysis> analyses;

  const HistoryStatisticsHeader({
    super.key,
    required this.analyses,
  });

  @override
  Widget build(BuildContext context) {
    if (analyses.isEmpty) {
      return const SizedBox.shrink();
    }

    final stats = _calculateStatistics();

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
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
              const Icon(
                Icons.analytics,
                color: AppColors.accent,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Analysis Statistics',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Main statistics row
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Total',
                  value: '${stats['total']}',
                  icon: Icons.assessment,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Completed',
                  value: '${stats['completed']}',
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Favorites',
                  value: '${stats['favorites']}',
                  icon: Icons.favorite,
                  color: Colors.pink,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Recent analysis info
          if (stats['mostRecent'] != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.schedule,
                    color: AppColors.accent,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Most recent: ${_formatRecentDate(stats['mostRecent'] as DateTime)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Type breakdown
          if (stats['typeBreakdown'] != null) ...[
            const Text(
              'Analysis Types',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: (stats['typeBreakdown'] as Map<ChartAnalysisType, int>)
                  .entries
                  .map((entry) => _buildTypeBreakdownChip(entry.key, entry.value))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTypeBreakdownChip(ChartAnalysisType type, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.accent.withOpacity(0.3),
          width: 0.5,
        ),
      ),
      child: Text(
        '${type.displayName}: $count',
        style: const TextStyle(
          color: AppColors.accent,
          fontSize: 11,
        ),
      ),
    );
  }

  Map<String, dynamic> _calculateStatistics() {
    final total = analyses.length;
    final completed = analyses.where((a) => a.status == AnalysisStatus.completed).length;
    final favorites = analyses.where((a) => a.isFavorite).length;

    DateTime? mostRecent;
    if (analyses.isNotEmpty) {
      mostRecent = analyses.map((a) => a.createdAt).reduce((a, b) => a.isAfter(b) ? a : b);
    }

    // Calculate type breakdown
    final Map<ChartAnalysisType, int> typeBreakdown = {};
    for (final analysis in analyses) {
      typeBreakdown[analysis.analysisType] = (typeBreakdown[analysis.analysisType] ?? 0) + 1;
    }

    return {
      'total': total,
      'completed': completed,
      'favorites': favorites,
      'mostRecent': mostRecent,
      'typeBreakdown': typeBreakdown,
    };
  }

  String _formatRecentDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM dd, yyyy').format(date);
    }
  }
}