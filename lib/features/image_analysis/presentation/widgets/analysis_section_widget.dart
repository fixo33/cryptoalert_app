import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_result_page.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_point_widget.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/image_identifier_widget.dart';

class AnalysisSectionWidget extends StatefulWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<AnalysisItem> items;
  final List<String> imageUrls;
  final Function(String sectionTitle, List<AnalysisItem> items) onShare;
  final Function(String itemId) onToggleFavorite;

  const AnalysisSectionWidget({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.items,
    required this.imageUrls,
    required this.onShare,
    required this.onToggleFavorite,
  });

  @override
  State<AnalysisSectionWidget> createState() => _AnalysisSectionWidgetState();
}

class _AnalysisSectionWidgetState extends State<AnalysisSectionWidget>
    with TickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  late Animation<double> _iconRotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _iconRotationAnimation = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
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
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.iconColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          _buildSectionHeader(),
          SizeTransition(
            sizeFactor: _expandAnimation,
            child: _buildSectionContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return InkWell(
      onTap: _toggleExpansion,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: widget.iconColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                widget.icon,
                color: widget.iconColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${widget.items.length} ${widget.items.length == 1 ? 'elemento' : 'elementos'}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            // Image count indicator
            if (widget.imageUrls.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${widget.imageUrls.length}',
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            // Share button
            IconButton(
              icon: const Icon(Icons.share, size: 18),
              color: AppColors.accent.withOpacity(0.7),
              onPressed: () => widget.onShare(widget.title, widget.items),
              tooltip: 'Compartir sección',
            ),
            // Expand/collapse button
            RotationTransition(
              turns: _iconRotationAnimation,
              child: Icon(
                Icons.expand_more,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionContent() {
    return Container(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      child: Column(
        children: [
          // Image identification row
          if (widget.imageUrls.isNotEmpty) ...[
            _buildImageIdentificationRow(),
            const SizedBox(height: 12),
          ],

          // Analysis points
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = widget.items[index];
              return AnalysisPointWidget(
                item: item,
                imageIndex: _getImageIndexForItem(item, index),
                onToggleFavorite: widget.onToggleFavorite,
                onShare: () => _shareItem(item),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildImageIdentificationRow() {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: widget.imageUrls.asMap().entries.map((entry) {
        final index = entry.key;
        final imageUrl = entry.value;

        return ImageIdentifierWithPreview(
          imageUrl: imageUrl,
          imageIndex: index + 1,
          size: 40,
        );
      }).toList(),
    );
  }

  int _getImageIndexForItem(AnalysisItem item, int itemIndex) {
    // Simple mapping: distribute items across available images
    if (widget.imageUrls.isEmpty) return 0;
    return (itemIndex % widget.imageUrls.length) + 1;
  }

  void _shareItem(AnalysisItem item) {
    HapticFeedback.lightImpact();
    widget.onShare('${widget.title} - Elemento', [item]);
  }
}
