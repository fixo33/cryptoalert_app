import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/chart_analysis_bloc/chart_analysis_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/bloc/favorites_bloc/favorites_bloc.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_section_widget.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_error_widget.dart';
import 'package:tradevigil/features/image_analysis/presentation/widgets/analysis_share_widget.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/risk_assessment.dart';
import 'package:tradevigil/features/image_analysis/domain/enums/technical_pattern_type.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/price_target.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';

class AnalysisResultPage extends StatefulWidget {
  final ChartAnalysis? analysis;

  const AnalysisResultPage({
    super.key,
    this.analysis,
  });

  @override
  State<AnalysisResultPage> createState() => _AnalysisResultPageState();
}

class _AnalysisResultPageState extends State<AnalysisResultPage>
    with TickerProviderStateMixin {
  late ScrollController _scrollController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FuturisticBackground(
        child: SafeArea(
          child: BlocBuilder<ChartAnalysisBloc, ChartAnalysisState>(
            builder: (context, state) {
              final analysisData = widget.analysis ??
                  (state is ChartAnalysisCompleted ? state.analysis : null);

              if (analysisData?.analysisResult == null) {
                return _buildErrorState();
              }

              return _buildResultContent(analysisData!);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildAppBar(),
          const SizedBox(height: 32),
          const Expanded(
            child: AnalysisErrorWidget(
              errorMessage: 'No analysis results found',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultContent(ChartAnalysis analysis) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          _buildAppBar(),
          _buildAnalysisHeader(analysis),
          Expanded(
            child: _buildAnalysisContent(analysis),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => NavigatorService.goBack(),
          ),
          const Expanded(
            child: Text(
              'Analysis Results',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.accent),
            onPressed: () => _shareCompleteAnalysis(),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisHeader(ChartAnalysis analysis) {
    final result = analysis.analysisResult!;
    final imageCount = analysis.imageUrls.length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$imageCount ${imageCount == 1 ? 'Image' : 'Images'}',
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getConfidenceColor(result.confidence).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Confidence: ${(result.confidence * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: _getConfidenceColor(result.confidence),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            analysis.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (result.summary.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              result.summary,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAnalysisContent(ChartAnalysis analysis) {
    final result = analysis.analysisResult!;

    return BlocBuilder<FavoritesBloc, FavoritesState>(
      builder: (context, favoritesState) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: ListView(
            controller: _scrollController,
            children: [
              const SizedBox(height: 16),

              // Technical Patterns
              if (result.technicalPatterns.isNotEmpty)
                AnalysisSectionWidget(
                  title: 'Technical Patterns',
                  icon: Icons.trending_up,
                  iconColor: Colors.green,
                  items: result.technicalPatterns
                      .map((pattern) => AnalysisItem(
                            content: pattern.description,
                            confidence: pattern.confidence,
                            metadata: {
                              'type': pattern.type.value,
                              'priceLevel': pattern.priceLevel?.toString(),
                              'timeframe': pattern.timeframe,
                            },
                            category: 'patterns',
                            isFavorite: _isItemFavorite(
                              favoritesState,
                              analysis.id,
                              pattern.description,
                            ),
                          ))
                      .toList(),
                  imageUrls: analysis.imageUrls,
                  onShare: _shareSection,
                  onToggleFavorite: _toggleFavorite,
                ),

              const SizedBox(height: 16),

              // Price Targets
              if (result.priceTargets.isNotEmpty)
                AnalysisSectionWidget(
                  title: 'Price Targets',
                  icon: Icons.my_location,
                  iconColor: Colors.orange,
                  items: result.priceTargets
                      .map((target) => AnalysisItem(
                            content: target.description,
                            confidence: target.probability,
                            metadata: {
                              'type': target.type.value,
                              'price': target.price.toString(),
                              'probability': target.probability.toString(),
                            },
                            category: 'targets',
                            isFavorite: _isItemFavorite(
                              favoritesState,
                              analysis.id,
                              target.description,
                            ),
                          ))
                      .toList(),
                  imageUrls: analysis.imageUrls,
                  onShare: _shareSection,
                  onToggleFavorite: _toggleFavorite,
                ),

              const SizedBox(height: 16),

              // Risk Assessment
              AnalysisSectionWidget(
                title: 'Risk Assessment',
                icon: Icons.shield,
                iconColor: _getRiskColor(result.riskAssessment.riskLevel),
                items: [
                  AnalysisItem(
                    content: result.riskAssessment.recommendation,
                    confidence: _calculateRiskConfidence(result.riskAssessment.riskLevel),
                    metadata: {
                      'level': result.riskAssessment.riskLevel.value,
                      'ratio': '${result.riskAssessment.rewardRatio.toStringAsFixed(1)}:1',
                      'volatility': '${result.riskAssessment.volatilityIndex.toStringAsFixed(0)}%',
                      'factors': result.riskAssessment.riskFactors.join(', '),
                    },
                    category: 'risk',
                    isFavorite: _isItemFavorite(
                      favoritesState,
                      analysis.id,
                      result.riskAssessment.recommendation,
                    ),
                  ),
                ],
                imageUrls: analysis.imageUrls,
                onShare: _shareSection,
                onToggleFavorite: _toggleFavorite,
              ),

              // Advanced Analysis (if exists)
              if (result.wyckoffPhase != null ||
                  result.orderBlocks != null ||
                  result.smartMoneyFlow != null) ...[
                const SizedBox(height: 16),
                _buildAdvancedAnalysisSection(result, analysis.imageUrls, favoritesState),
              ],

              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAdvancedAnalysisSection(
    dynamic result,
    List<String> imageUrls,
    FavoritesState favoritesState,
  ) {
    final analysisData = widget.analysis ??
        (context.read<ChartAnalysisBloc>().state is ChartAnalysisCompleted
            ? (context.read<ChartAnalysisBloc>().state as ChartAnalysisCompleted).analysis
            : null);

    final items = <AnalysisItem>[];

    if (result.wyckoffPhase != null) {
      final content = 'Wyckoff Phase: ${result.wyckoffPhase}';
      items.add(AnalysisItem(
        content: content,
        confidence: 0.8,
        metadata: {'type': 'wyckoff'},
        category: 'advanced',
        isFavorite: _isItemFavorite(favoritesState, analysisData?.id, content),
      ));
    }

    if (result.orderBlocks != null && result.orderBlocks!.isNotEmpty) {
      for (final block in result.orderBlocks!) {
        final content = block.description ?? 'Order block detected';
        items.add(AnalysisItem(
          content: content,
          confidence: block.strength,
          metadata: {
            'type': 'order_block',
            'priceLevel': block.priceLevel.toString(),
          },
          category: 'advanced',
          isFavorite: _isItemFavorite(favoritesState, analysisData?.id, content),
        ));
      }
    }

    if (result.smartMoneyFlow != null) {
      final flow = result.smartMoneyFlow!;
      final content = flow.description ?? 'Smart money flow detected';
      items.add(AnalysisItem(
        content: content,
        confidence: flow.confidence,
        metadata: {
          'type': 'smart_money',
          'direction': flow.direction.value,
          'strength': flow.strength.toString(),
        },
        category: 'advanced',
        isFavorite: _isItemFavorite(favoritesState, analysisData?.id, content),
      ));
    }

    return AnalysisSectionWidget(
      title: 'Advanced Analysis',
      icon: Icons.psychology,
      iconColor: Colors.purple,
      items: items,
      imageUrls: imageUrls,
      onShare: _shareSection,
      onToggleFavorite: _toggleFavorite,
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return Colors.green;
    if (confidence >= 0.6) return Colors.orange;
    return Colors.red;
  }

  Color _getRiskColor(RiskLevel riskLevel) {
    switch (riskLevel) {
      case RiskLevel.low:
        return Colors.green;
      case RiskLevel.medium:
        return Colors.orange;
      case RiskLevel.high:
      case RiskLevel.extreme:
        return Colors.red;
    }
  }

  double _calculateRiskConfidence(RiskLevel riskLevel) {
    // Convert risk level to confidence percentage (inverted - lower risk = higher confidence)
    switch (riskLevel) {
      case RiskLevel.low:
        return 0.9; // 90% confidence for low risk
      case RiskLevel.medium:
        return 0.7; // 70% confidence for medium risk
      case RiskLevel.high:
        return 0.5; // 50% confidence for high risk
      case RiskLevel.extreme:
        return 0.3; // 30% confidence for extreme risk
    }
  }

  void _shareCompleteAnalysis() {
    final analysisData = widget.analysis ??
        (context.read<ChartAnalysisBloc>().state is ChartAnalysisCompleted
            ? (context.read<ChartAnalysisBloc>().state as ChartAnalysisCompleted).analysis
            : null);

    if (analysisData != null) {
      AnalysisShareWidget.showShareDialog(
        context,
        analysis: analysisData,
      );
    }
  }

  void _shareSection(String sectionTitle, List<AnalysisItem> items) {
    final analysisData = widget.analysis ??
        (context.read<ChartAnalysisBloc>().state is ChartAnalysisCompleted
            ? (context.read<ChartAnalysisBloc>().state as ChartAnalysisCompleted).analysis
            : null);

    AnalysisShareWidget.showShareDialog(
      context,
      sectionTitle: sectionTitle,
      items: items,
      imageUrls: analysisData?.imageUrls ?? [],
    );
  }

  void _toggleFavorite(String itemId) {
    HapticFeedback.lightImpact();

    final analysisData = widget.analysis ??
        (context.read<ChartAnalysisBloc>().state is ChartAnalysisCompleted
            ? (context.read<ChartAnalysisBloc>().state as ChartAnalysisCompleted).analysis
            : null);

    if (analysisData?.id != null) {
      context.read<FavoritesBloc>().add(
        ToggleFavoriteAnalysisPoint(analysisData!.id!, itemId),
      );
    }
  }

  bool _isItemFavorite(FavoritesState favoritesState, String? analysisId, String itemId) {
    if (analysisId == null || favoritesState is! FavoritesLoaded) {
      return false;
    }
    return favoritesState.isAnalysisPointFavorite(analysisId, itemId);
  }
}

// Data class for analysis items
class AnalysisItem {
  final String content;
  final double confidence;
  final Map<String, String?> metadata;
  final String category;
  final bool isFavorite;

  const AnalysisItem({
    required this.content,
    required this.confidence,
    required this.metadata,
    required this.category,
    this.isFavorite = false,
  });
}