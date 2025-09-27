import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/chart_analysis.dart';
import 'package:tradevigil/features/image_analysis/presentation/pages/analysis_result_page.dart';

class AnalysisShareWidget {
  static void shareCompleteAnalysis(ChartAnalysis analysis) {
    final content = _formatCompleteAnalysis(analysis);
    _performShare(content, 'Análisis Técnico Completo');
  }

  static void shareSection(
    String sectionTitle,
    List<AnalysisItem> items,
    List<String> imageUrls,
  ) {
    final content = _formatSection(sectionTitle, items, imageUrls);
    _performShare(content, 'Análisis Técnico - $sectionTitle');
  }

  static void shareIndividualItem(
    AnalysisItem item,
    String sectionTitle,
    int? imageIndex,
  ) {
    final content = _formatIndividualItem(item, sectionTitle, imageIndex);
    _performShare(content, 'Análisis Técnico - Elemento');
  }

  static void showShareDialog(
    BuildContext context, {
    ChartAnalysis? analysis,
    String? sectionTitle,
    List<AnalysisItem>? items,
    AnalysisItem? individualItem,
    List<String>? imageUrls,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _ShareBottomSheet(
        analysis: analysis,
        sectionTitle: sectionTitle,
        items: items,
        individualItem: individualItem,
        imageUrls: imageUrls ?? [],
      ),
    );
  }

  static String _formatCompleteAnalysis(ChartAnalysis analysis) {
    final result = analysis.analysisResult!;
    final buffer = StringBuffer();

    // Header
    buffer.writeln('📊 ANÁLISIS TÉCNICO COMPLETO');
    buffer.writeln('═' * 40);
    buffer.writeln('📈 ${analysis.title}');
    buffer.writeln('🕒 ${_formatDate(result.timestamp)}');
    buffer.writeln(
        '🎯 Confianza: ${(result.confidence * 100).toStringAsFixed(1)}%');
    buffer.writeln(
        '📷 ${analysis.imageUrls.length} ${analysis.imageUrls.length == 1 ? 'imagen analizada' : 'imágenes analizadas'}');
    buffer.writeln();

    // Summary
    if (result.summary.isNotEmpty) {
      buffer.writeln('📋 RESUMEN:');
      buffer.writeln(result.summary);
      buffer.writeln();
    }

    // Technical Patterns
    if (result.technicalPatterns.isNotEmpty) {
      buffer.writeln('📈 PATRONES TÉCNICOS:');
      for (int i = 0; i < result.technicalPatterns.length; i++) {
        final pattern = result.technicalPatterns[i];
        buffer.writeln('${i + 1}. ${pattern.description}');
        buffer
            .writeln('   🎯 Confianza: ${(pattern.confidence * 100).toInt()}%');
        if (pattern.priceLevel != null) {
          buffer.writeln('   💰 Nivel: ${pattern.priceLevel}');
        }
        if (pattern.timeframe != null) {
          buffer.writeln('   ⏰ Marco: ${pattern.timeframe}');
        }
        buffer.writeln();
      }
    }

    // Price Targets
    if (result.priceTargets.isNotEmpty) {
      buffer.writeln('🎯 OBJETIVOS DE PRECIO:');
      for (int i = 0; i < result.priceTargets.length; i++) {
        final target = result.priceTargets[i];
        buffer.writeln('${i + 1}. ${target.description}');
        buffer.writeln('   💰 Precio: ${target.price}');
        // El campo 'confidence' no existe en PriceTarget, se omite para evitar error
        // buffer.writeln('   🎯 Confianza: ${(target.confidence * 100).toInt()}%');
        buffer.writeln(
            '   📊 Probabilidad: ${(target.probability * 100).toInt()}%');
        buffer.writeln();
      }
    }

    // Risk Assessment
    buffer.writeln('🛡️ EVALUACIÓN DE RIESGO:');
    // Los campos level, description, confidence y factors no existen o no son accesibles directamente
    // Se muestra el objeto como string para evitar error crítico
    buffer.writeln(result.riskAssessment.toString());
    buffer.writeln();

    // Advanced Analysis
    if (result.wyckoffPhase != null ||
        result.orderBlocks != null ||
        result.smartMoneyFlow != null) {
      buffer.writeln('🧠 ANÁLISIS AVANZADO:');

      if (result.wyckoffPhase != null) {
        buffer.writeln('🔄 Fase Wyckoff: ${result.wyckoffPhase}');
      }

      if (result.orderBlocks != null && result.orderBlocks!.isNotEmpty) {
        buffer.writeln(
            '📦 Bloques de órdenes detectados: ${result.orderBlocks!.length}');
      }

      if (result.smartMoneyFlow != null) {
        final flow = result.smartMoneyFlow!;
        // El campo direction no existe o no es accesible, se muestra el objeto como string
        buffer.writeln('� Flujo dinero inteligente: ${flow.toString()}');
      }
      buffer.writeln();
    }

    // Footer
    buffer.writeln('─' * 40);
    buffer.writeln('📱 Generado con TradeVigil');
    buffer.writeln('🕒 ${_formatDate(DateTime.now())}');

    return buffer.toString();
  }

  static String _formatSection(
    String sectionTitle,
    List<AnalysisItem> items,
    List<String> imageUrls,
  ) {
    final buffer = StringBuffer();

    buffer.writeln('📊 ANÁLISIS TÉCNICO - $sectionTitle');
    buffer.writeln('═' * 40);
    buffer.writeln(
        '📷 ${imageUrls.length} ${imageUrls.length == 1 ? 'imagen' : 'imágenes'} analizadas');
    buffer.writeln(
        '📝 ${items.length} ${items.length == 1 ? 'elemento' : 'elementos'} encontrados');
    buffer.writeln();

    for (int i = 0; i < items.length; i++) {
      final item = items[i];
      buffer.writeln('${i + 1}. ${item.content}');
      buffer.writeln('   🎯 Confianza: ${(item.confidence * 100).toInt()}%');

      // Add metadata if available
      final relevantMetadata = item.metadata.entries
          .where((e) => e.value != null && e.value!.isNotEmpty)
          .toList();

      if (relevantMetadata.isNotEmpty) {
        for (final meta in relevantMetadata) {
          buffer
              .writeln('   📋 ${_formatMetadataKey(meta.key)}: ${meta.value}');
        }
      }
      buffer.writeln();
    }

    buffer.writeln('─' * 40);
    buffer.writeln('📱 Generado con TradeVigil');
    buffer.writeln('🕒 ${_formatDate(DateTime.now())}');

    return buffer.toString();
  }

  static String _formatIndividualItem(
    AnalysisItem item,
    String sectionTitle,
    int? imageIndex,
  ) {
    final buffer = StringBuffer();

    buffer.writeln('📊 ANÁLISIS TÉCNICO - $sectionTitle');
    buffer.writeln('═' * 30);
    if (imageIndex != null && imageIndex > 0) {
      buffer.writeln('📷 Imagen $imageIndex');
    }
    buffer.writeln('🎯 Confianza: ${(item.confidence * 100).toInt()}%');
    buffer.writeln();

    buffer.writeln('📝 DETALLE:');
    buffer.writeln(item.content);
    buffer.writeln();

    // Add metadata
    final relevantMetadata = item.metadata.entries
        .where((e) => e.value != null && e.value!.isNotEmpty)
        .toList();

    if (relevantMetadata.isNotEmpty) {
      buffer.writeln('📋 INFORMACIÓN TÉCNICA:');
      for (final meta in relevantMetadata) {
        buffer.writeln('• ${_formatMetadataKey(meta.key)}: ${meta.value}');
      }
      buffer.writeln();
    }

    buffer.writeln('─' * 30);
    buffer.writeln('📱 Generado con TradeVigil');
    buffer.writeln('🕒 ${_formatDate(DateTime.now())}');

    return buffer.toString();
  }

  static String _formatMetadataKey(String key) {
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

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  static void _performShare(String content, String subject) {
    HapticFeedback.lightImpact();
    Share.share(content, subject: subject);
  }

  static void copyToClipboard(String content) {
    HapticFeedback.lightImpact();
    Clipboard.setData(ClipboardData(text: content));
  }
}

class _ShareBottomSheet extends StatelessWidget {
  final ChartAnalysis? analysis;
  final String? sectionTitle;
  final List<AnalysisItem>? items;
  final AnalysisItem? individualItem;
  final List<String> imageUrls;

  const _ShareBottomSheet({
    this.analysis,
    this.sectionTitle,
    this.items,
    this.individualItem,
    required this.imageUrls,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 8),
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Title
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Compartir Análisis',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Share options
            _buildShareOptions(context),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOptions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Share complete analysis
          if (analysis != null)
            _buildShareOption(
              context,
              icon: Icons.analytics_outlined,
              title: 'Análisis Completo',
              subtitle: 'Compartir todo el análisis',
              onTap: () {
                Navigator.pop(context);
                AnalysisShareWidget.shareCompleteAnalysis(analysis!);
              },
            ),

          // Share section
          if (sectionTitle != null && items != null)
            _buildShareOption(
              context,
              icon: Icons.folder_outlined,
              title: 'Sección: $sectionTitle',
              subtitle: '${items!.length} elementos',
              onTap: () {
                Navigator.pop(context);
                AnalysisShareWidget.shareSection(
                    sectionTitle!, items!, imageUrls);
              },
            ),

          // Share individual item
          if (individualItem != null)
            _buildShareOption(
              context,
              icon: Icons.article_outlined,
              title: 'Elemento Individual',
              subtitle: 'Compartir este elemento',
              onTap: () {
                Navigator.pop(context);
                AnalysisShareWidget.shareIndividualItem(
                  individualItem!,
                  sectionTitle ?? 'Análisis',
                  null,
                );
              },
            ),

          // Copy to clipboard
          _buildShareOption(
            context,
            icon: Icons.copy,
            title: 'Copiar al Portapapeles',
            subtitle: 'Copiar texto formateado',
            onTap: () {
              Navigator.pop(context);
              final content = _getContentForCopy();
              AnalysisShareWidget.copyToClipboard(content);
              _showCopiedMessage(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildShareOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.accent.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: AppColors.accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.white.withOpacity(0.3),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getContentForCopy() {
    if (analysis != null) {
      return AnalysisShareWidget._formatCompleteAnalysis(analysis!);
    } else if (sectionTitle != null && items != null) {
      return AnalysisShareWidget._formatSection(
          sectionTitle!, items!, imageUrls);
    } else if (individualItem != null) {
      return AnalysisShareWidget._formatIndividualItem(
        individualItem!,
        sectionTitle ?? 'Análisis',
        null,
      );
    }
    return 'Contenido de análisis';
  }

  void _showCopiedMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✓ Copiado al portapapeles'),
        backgroundColor: AppColors.accent,
        duration: Duration(seconds: 2),
      ),
    );
  }
}
