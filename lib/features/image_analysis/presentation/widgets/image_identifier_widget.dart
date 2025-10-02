import 'package:flutter/material.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/shared/presentation/widgets/authenticated_image.dart';

class ImageIdentifierWidget extends StatelessWidget {
  final String imageUrl;
  final int imageIndex;
  final double size;
  final bool showLabel;
  final VoidCallback? onTap;

  const ImageIdentifierWidget({
    super.key,
    required this.imageUrl,
    required this.imageIndex,
    this.size = 50,
    this.showLabel = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.accent.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Image thumbnail
              _buildImageThumbnail(),

              // Overlay with image number
              if (showLabel) _buildImageLabel(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageThumbnail() {
    return AuthenticatedImage(
      imageUrl: imageUrl,
      fit: BoxFit.cover,
      width: size,
      height: size,
      loadingWidget: _buildPlaceholder(),
      errorWidget: _buildErrorWidget(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppColors.primary.withOpacity(0.3),
      child: Center(
        child: SizedBox(
          width: size * 0.4,
          height: size * 0.4,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColors.accent.withOpacity(0.6),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      color: AppColors.primary.withOpacity(0.3),
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Colors.white.withOpacity(0.5),
          size: size * 0.4,
        ),
      ),
    );
  }

  Widget _buildImageLabel() {
    return Positioned(
      top: 2,
      right: 2,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(4),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          imageIndex.toString(),
          style: TextStyle(
            color: AppColors.primary,
            fontSize: size * 0.2,
            fontWeight: FontWeight.bold,
            height: 1,
          ),
        ),
      ),
    );
  }
}

// Extended version with full image preview capability
class ImageIdentifierWithPreview extends StatelessWidget {
  final String imageUrl;
  final int imageIndex;
  final double size;

  const ImageIdentifierWithPreview({
    super.key,
    required this.imageUrl,
    required this.imageIndex,
    this.size = 50,
  });

  @override
  Widget build(BuildContext context) {
    return ImageIdentifierWidget(
      imageUrl: imageUrl,
      imageIndex: imageIndex,
      size: size,
      onTap: () => _showImagePreview(context),
    );
  }

  void _showImagePreview(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AdvancedImageViewer(
          imageUrl: imageUrl,
          imageIndex: imageIndex,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
        opaque: false,
      ),
    );
  }
}

// Advanced image viewer with zoom, pan and controls
class AdvancedImageViewer extends StatefulWidget {
  final String imageUrl;
  final int imageIndex;

  const AdvancedImageViewer({
    super.key,
    required this.imageUrl,
    required this.imageIndex,
  });

  @override
  State<AdvancedImageViewer> createState() => _AdvancedImageViewerState();
}

class _AdvancedImageViewerState extends State<AdvancedImageViewer>
    with TickerProviderStateMixin {
  late TransformationController _transformationController;
  late AnimationController _scaleAnimationController;
  late Animation<Matrix4> _scaleAnimation;

  double _currentScale = 1.0;
  static const double _minScale = 0.5;
  static const double _maxScale = 5.0;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
    _scaleAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _transformationController.dispose();
    _scaleAnimationController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _scaleAnimation = Matrix4Tween(
      begin: _transformationController.value,
      end: Matrix4.identity(),
    ).animate(CurvedAnimation(
      parent: _scaleAnimationController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimationController.reset();
    _scaleAnimation.addListener(() {
      _transformationController.value = _scaleAnimation.value;
    });
    _scaleAnimationController.forward();
    setState(() {
      _currentScale = 1.0;
    });
  }

  void _zoomIn() {
    final double newScale = (_currentScale * 1.5).clamp(_minScale, _maxScale);
    _animateScale(newScale);
  }

  void _zoomOut() {
    final double newScale = (_currentScale / 1.5).clamp(_minScale, _maxScale);
    _animateScale(newScale);
  }

  void _animateScale(double targetScale) {
    final Matrix4 currentMatrix = _transformationController.value.clone();
    final Matrix4 targetMatrix = Matrix4.identity()..scale(targetScale);

    _scaleAnimation = Matrix4Tween(
      begin: currentMatrix,
      end: targetMatrix,
    ).animate(CurvedAnimation(
      parent: _scaleAnimationController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimationController.reset();
    _scaleAnimation.addListener(() {
      _transformationController.value = _scaleAnimation.value;
    });
    _scaleAnimationController.forward();

    setState(() {
      _currentScale = targetScale;
    });
  }

  void _onInteractionUpdate(ScaleUpdateDetails details) {
    setState(() {
      _currentScale = _transformationController.value.getMaxScaleOnAxis();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Stack(
          children: [
            // Main interactive image viewer
            Center(
              child: InteractiveViewer(
                transformationController: _transformationController,
                minScale: _minScale,
                maxScale: _maxScale,
                onInteractionUpdate: _onInteractionUpdate,
                child: AuthenticatedImage(
                  imageUrl: widget.imageUrl,
                  fit: BoxFit.contain,
                  loadingWidget: Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: MediaQuery.of(context).size.height * 0.6,
                    color: AppColors.primary.withOpacity(0.3),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.accent,
                            ),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Cargando imagen...',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  errorWidget: Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: MediaQuery.of(context).size.height * 0.6,
                    color: AppColors.primary.withOpacity(0.3),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 64,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Error al cargar la imagen',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Top bar with title and close button
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black87,
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        'Imagen ${widget.imageIndex}',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 28,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom controls
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black87,
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Zoom out
                    _buildControlButton(
                      icon: Icons.zoom_out,
                      onPressed: _currentScale > _minScale ? _zoomOut : null,
                      tooltip: 'Reducir zoom',
                    ),

                    // Reset zoom
                    _buildControlButton(
                      icon: Icons.fit_screen,
                      onPressed: _currentScale != 1.0 ? _resetZoom : null,
                      tooltip: 'Ajustar a pantalla',
                    ),

                    // Zoom in
                    _buildControlButton(
                      icon: Icons.zoom_in,
                      onPressed: _currentScale < _maxScale ? _zoomIn : null,
                      tooltip: 'Aumentar zoom',
                    ),

                    // Scale indicator
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${(_currentScale * 100).round()}%',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required String tooltip,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: onPressed != null
            ? AppColors.primary.withOpacity(0.8)
            : AppColors.primary.withOpacity(0.3),
        borderRadius: BorderRadius.circular(25),
      ),
      child: IconButton(
        icon: Icon(
          icon,
          color: onPressed != null
              ? AppColors.accent
              : AppColors.accent.withOpacity(0.5),
        ),
        onPressed: onPressed,
        tooltip: tooltip,
      ),
    );
  }
}
