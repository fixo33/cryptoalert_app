import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_result_page.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_share_widget.dart';

class AnalysisPointWidget extends StatefulWidget {
  final AnalysisItem item;
  final int imageIndex;
  final Function(String itemId) onToggleFavorite;
  final VoidCallback onShare;

  const AnalysisPointWidget({
    super.key,
    required this.item,
    required this.imageIndex,
    required this.onToggleFavorite,
    required this.onShare,
  });

  @override
  State<AnalysisPointWidget> createState() => _AnalysisPointWidgetState();
}

class _AnalysisPointWidgetState extends State<AnalysisPointWidget>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getConfidenceColor(widget.item.confidence).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildMainContent(),
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: _buildExpandedContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return InkWell(
      onTap: _toggleExpansion,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image identifier
                if (widget.imageIndex > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Img ${widget.imageIndex}',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],

                // Content
                Expanded(
                  child: Text(
                    widget.item.content,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),

                // Confidence indicator
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getConfidenceColor(widget.item.confidence).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${(widget.item.confidence * 100).toInt()}%',
                    style: TextStyle(
                      color: _getConfidenceColor(widget.item.confidence),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Action buttons row
            Row(
              children: [
                // Category indicator
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(widget.item.category).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _getCategoryDisplayName(widget.item.category),
                    style: TextStyle(
                      color: _getCategoryColor(widget.item.category),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const Spacer(),

                // Favorite button
                InkWell(
                  onTap: () => widget.onToggleFavorite(widget.item.content),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      widget.item.isFavorite ? Icons.star : Icons.star_border,
                      size: 16,
                      color: widget.item.isFavorite
                          ? Colors.amber
                          : Colors.white.withOpacity(0.5),
                    ),
                  ),
                ),

                const SizedBox(width: 4),

                // Share button
                InkWell(
                  onTap: () => _shareIndividualItem(context),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.share,
                      size: 16,
                      color: AppColors.accent.withOpacity(0.7),
                    ),
                  ),
                ),

                const SizedBox(width: 4),

                // Expand indicator
                Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  size: 16,
                  color: Colors.white.withOpacity(0.5),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedContent() {
    if (widget.item.metadata.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(
            color: Colors.white.withOpacity(0.1),
            height: 1,
          ),
          const SizedBox(height: 8),

          Text(
            'Detalles técnicos:',
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),

          ...widget.item.metadata.entries
              .where((entry) => entry.value != null && entry.value!.isNotEmpty)
              .map((entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_formatMetadataKey(entry.key)}: ',
                          style: TextStyle(
                            color: AppColors.accent.withOpacity(0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            _formatMetadataValue(entry.value!),
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ))
              .toList(),
        ],
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.6) return Colors.orange;
    return Colors.red;
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'patrones':
        return Colors.green;
      case 'objetivos':
        return Colors.orange;
      case 'riesgo':
        return Colors.red;
      case 'avanzado':
        return Colors.purple;
      default:
        return AppColors.accent;
    }
  }

  String _getCategoryDisplayName(String category) {
    switch (category.toLowerCase()) {
      case 'patrones':
        return 'Patrón';
      case 'objetivos':
        return 'Objetivo';
      case 'riesgo':
        return 'Riesgo';
      case 'avanzado':
        return 'Avanzado';
      default:
        return category;
    }
  }

  String _formatMetadataKey(String key) {
    switch (key.toLowerCase()) {
      case 'type':
        return 'Tipo';
      case 'pricelevel':
        return 'Nivel precio';
      case 'timeframe':
        return 'Marco temporal';
      case 'price':
        return 'Precio';
      case 'probability':
        return 'Probabilidad';
      case 'level':
        return 'Nivel';
      case 'factors':
        return 'Factores';
      case 'direction':
        return 'Dirección';
      case 'strength':
        return 'Fuerza';
      default:
        return key;
    }
  }

  String _formatMetadataValue(String value) {
    // Format known value patterns
    if (value.contains('_')) {
      return value.split('_').map((word) =>
          word[0].toUpperCase() + word.substring(1).toLowerCase()).join(' ');
    }

    return value;
  }

  void _shareIndividualItem(BuildContext context) {
    AnalysisShareWidget.showShareDialog(
      context,
      individualItem: widget.item,
      sectionTitle: _getCategoryDisplayName(widget.item.category),
    );
  }
}