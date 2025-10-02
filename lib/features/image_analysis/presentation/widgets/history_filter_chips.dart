import 'package:flutter/material.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/chart_analysis_type.dart';

class HistoryFilterChips extends StatelessWidget {
  final String? selectedPeriod;
  final ChartAnalysisType? selectedType;
  final Function({
    String? period,
    ChartAnalysisType? type,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) onFiltersChanged;

  const HistoryFilterChips({
    super.key,
    this.selectedPeriod,
    this.selectedType,
    required this.onFiltersChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Period filters
        const Text(
          'Time Period',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildPeriodChip('Today', 'today'),
            _buildPeriodChip('This Week', 'week'),
            _buildPeriodChip('This Month', 'month'),
            _buildPeriodChip('Custom Range', 'custom'),
            if (selectedPeriod != null)
              _buildClearChip('Clear Period', () {
                onFiltersChanged(
                  period: null,
                  type: selectedType,
                );
              }),
          ],
        ),

        const SizedBox(height: 16),

        // Analysis type filters
        // const Text(
        //   'Analysis Type',
        //   style: TextStyle(
        //     color: Colors.white,
        //     fontSize: 14,
        //     fontWeight: FontWeight.w500,
        //   ),
        // ),
        // const SizedBox(height: 8),
        // Wrap(
        //   spacing: 8,
        //   runSpacing: 8,
        //   children: [
        //     ...ChartAnalysisType.values.map(
        //       (type) => _buildTypeChip(type.displayName, type),
        //     ),
        //     if (selectedType != null)
        //       _buildClearChip('Clear Type', () {
        //         onFiltersChanged(
        //           period: selectedPeriod,
        //           type: null,
        //         );
        //       }),
        //   ],
        // ),
      ],
    );
  }

  Widget _buildPeriodChip(String label, String value) {
    final isSelected = selectedPeriod == value;

    return GestureDetector(
      onTap: () {
        if (value == 'custom') {
          _showCustomDateRangePicker();
        } else {
          final dates = _calculateDateRange(value);
          onFiltersChanged(
            period: value,
            type: selectedType,
            dateFrom: dates['from'],
            dateTo: dates['to'],
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : AppColors.blendedOverlay,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.accent
                : AppColors.accent.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppColors.primary : Colors.white,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // Removed: Not used currently, kept for potential future use
  // Widget _buildTypeChip(String label, ChartAnalysisType type) {
  //   final isSelected = selectedType == type;
  //
  //   return GestureDetector(
  //     onTap: () {
  //       onFiltersChanged(
  //         period: selectedPeriod,
  //         type: isSelected ? null : type,
  //       );
  //     },
  //     child: Container(
  //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //       decoration: BoxDecoration(
  //         color: isSelected ? AppColors.accent : AppColors.blendedOverlay,
  //         borderRadius: BorderRadius.circular(16),
  //         border: Border.all(
  //           color: isSelected
  //               ? AppColors.accent
  //               : AppColors.accent.withOpacity(0.3),
  //           width: 1,
  //         ),
  //       ),
  //       child: Text(
  //         label,
  //         style: TextStyle(
  //           color: isSelected ? AppColors.primary : Colors.white,
  //           fontSize: 12,
  //           fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildClearChip(String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.red.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.clear,
              color: Colors.red,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, DateTime?> _calculateDateRange(String period) {
    final now = DateTime.now();
    DateTime? fromDate;
    DateTime? toDate = now;

    switch (period) {
      case 'today':
        fromDate = DateTime(now.year, now.month, now.day);
        break;
      case 'week':
        fromDate = now.subtract(Duration(days: now.weekday - 1));
        fromDate = DateTime(fromDate.year, fromDate.month, fromDate.day);
        break;
      case 'month':
        fromDate = DateTime(now.year, now.month, 1);
        break;
      default:
        fromDate = null;
        toDate = null;
    }

    return {'from': fromDate, 'to': toDate};
  }

  void _showCustomDateRangePicker() async {
    // This would need context, so we'll need to modify the structure
    // For now, we'll just indicate custom range selection
    onFiltersChanged(
      period: 'custom',
      type: selectedType,
    );
  }
}
