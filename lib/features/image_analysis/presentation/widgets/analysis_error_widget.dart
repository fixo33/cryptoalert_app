import 'package:flutter/material.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';

enum ErrorType {
  network,
  quota,
  processing,
  timeout,
  server,
  unknown,
}

class AnalysisErrorWidget extends StatefulWidget {
  final String errorMessage;
  final ErrorType? errorType;
  final bool isTimeout;
  final Duration? timeoutDuration;
  final bool canRetry;
  final VoidCallback? onRetry;
  final VoidCallback? onCancel;
  final int retryAttempts;
  final int maxRetryAttempts;

  const AnalysisErrorWidget({
    super.key,
    required this.errorMessage,
    this.errorType,
    this.isTimeout = false,
    this.timeoutDuration,
    this.canRetry = true,
    this.onRetry,
    this.onCancel,
    this.retryAttempts = 0,
    this.maxRetryAttempts = 3,
  });

  @override
  State<AnalysisErrorWidget> createState() => _AnalysisErrorWidgetState();
}

class _AnalysisErrorWidgetState extends State<AnalysisErrorWidget>
    with TickerProviderStateMixin {
  late AnimationController _shakeController;
  late AnimationController _pulseController;
  late Animation<double> _shakeAnimation;
  late Animation<double> _pulseAnimation;

  bool _isRetrying = false;
  int _retryCountdown = 0;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _startAnimations();
  }

  void _setupAnimations() {
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _shakeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    ));

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
  }

  void _startAnimations() {
    _shakeController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  ErrorType _getErrorType() {
    if (widget.errorType != null) return widget.errorType!;
    if (widget.isTimeout) return ErrorType.timeout;

    final message = widget.errorMessage.toLowerCase();
    if (message.contains('network') || message.contains('connection')) {
      return ErrorType.network;
    } else if (message.contains('quota') || message.contains('limit')) {
      return ErrorType.quota;
    } else if (message.contains('server') || message.contains('503') || message.contains('500')) {
      return ErrorType.server;
    } else if (message.contains('processing') || message.contains('analysis')) {
      return ErrorType.processing;
    }
    return ErrorType.unknown;
  }

  Map<String, dynamic> _getErrorConfig() {
    final errorType = _getErrorType();

    switch (errorType) {
      case ErrorType.network:
        return {
          'icon': Icons.wifi_off_outlined,
          'color': Colors.orange,
          'title': 'Connection Lost',
          'description': 'Check your internet connection and try again.',
          'canRetry': true,
          'priority': 'medium',
        };
      case ErrorType.quota:
        return {
          'icon': Icons.account_balance_wallet_outlined,
          'color': Colors.purple,
          'title': 'Quota Exceeded',
          'description': 'You\'ve reached your analysis limit. Upgrade your plan or try again tomorrow.',
          'canRetry': false,
          'priority': 'high',
        };
      case ErrorType.processing:
        return {
          'icon': Icons.error_outline,
          'color': Colors.red,
          'title': 'Processing Error',
          'description': 'Something went wrong while analyzing your images.',
          'canRetry': true,
          'priority': 'high',
        };
      case ErrorType.timeout:
        return {
          'icon': Icons.timer_off_outlined,
          'color': Colors.amber,
          'title': 'Analysis Timeout',
          'description': 'The analysis took too long to complete. This might be due to large images or server load.',
          'canRetry': true,
          'priority': 'medium',
        };
      case ErrorType.server:
        return {
          'icon': Icons.dns_outlined,
          'color': Colors.red,
          'title': 'Server Error',
          'description': 'Our servers are experiencing issues. Please try again in a few minutes.',
          'canRetry': true,
          'priority': 'high',
        };
      case ErrorType.unknown:
      default:
        return {
          'icon': Icons.help_outline,
          'color': Colors.grey,
          'title': 'Unknown Error',
          'description': 'An unexpected error occurred. Please try again.',
          'canRetry': true,
          'priority': 'medium',
        };
    }
  }

  Future<void> _handleRetry() async {
    if (!widget.canRetry || widget.onRetry == null) return;

    setState(() {
      _isRetrying = true;
      _retryCountdown = 3;
    });

    // Countdown animation
    for (int i = 3; i > 0; i--) {
      if (mounted) {
        setState(() {
          _retryCountdown = i;
        });
        await Future.delayed(const Duration(seconds: 1));
      }
    }

    if (mounted) {
      setState(() {
        _isRetrying = false;
        _retryCountdown = 0;
      });
      widget.onRetry!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = _getErrorConfig();

    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        final offset = sin(_shakeAnimation.value * 3.14159 * 8) * 2;
        return Transform.translate(
          offset: Offset(offset, 0),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  config['color'].withValues(alpha: 0.1),
                  config['color'].withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: config['color'].withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildErrorHeader(config),
                const SizedBox(height: 16),
                _buildErrorDetails(config),
                if (widget.isTimeout && widget.timeoutDuration != null) ...[
                  const SizedBox(height: 12),
                  _buildTimeoutDetails(),
                ],
                if (widget.retryAttempts > 0) ...[
                  const SizedBox(height: 12),
                  _buildRetryAttempts(),
                ],
                const SizedBox(height: 20),
                _buildActionButtons(config),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorHeader(Map<String, dynamic> config) {
    return Row(
      children: [
        ScaleTransition(
          scale: _pulseAnimation,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  config['color'].withValues(alpha: 0.3),
                  config['color'].withValues(alpha: 0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              config['icon'],
              color: config['color'],
              size: 28,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                config['title'],
                style: TextStyle(
                  color: config['color'],
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _getPriorityText(config['priority']),
                style: TextStyle(
                  color: config['color'].withValues(alpha: 0.7),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        if (config['priority'] == 'high')
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: config['color'].withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'HIGH',
              style: TextStyle(
                color: config['color'],
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildErrorDetails(Map<String, dynamic> config) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          config['description'],
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 16,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: Colors.white.withValues(alpha: 0.7),
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.errorMessage,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTimeoutDetails() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.amber.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.access_time,
            color: Colors.amber,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Timeout after ${_formatDuration(widget.timeoutDuration!)}',
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetryAttempts() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.refresh,
            color: Colors.orange,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Retry attempt ${widget.retryAttempts} of ${widget.maxRetryAttempts}',
              style: const TextStyle(
                color: Colors.orange,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(Map<String, dynamic> config) {
    if (_isRetrying) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Retrying in $_retryCountdown...',
              style: const TextStyle(
                color: AppColors.accent,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        if (widget.onCancel != null)
          Expanded(
            child: ElevatedButton(
              onPressed: widget.onCancel,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.withValues(alpha: 0.2),
                foregroundColor: Colors.white,
                side: BorderSide(
                  color: Colors.grey.withValues(alpha: 0.3),
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
              ),
              child: const Text(
                'Go Back',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        if (widget.onCancel != null && widget.canRetry && config['canRetry'])
          const SizedBox(width: 12),
        if (widget.canRetry && config['canRetry'])
          Expanded(
            child: ElevatedButton(
              onPressed: widget.retryAttempts >= widget.maxRetryAttempts
                  ? null
                  : _handleRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: config['color'].withValues(alpha: 0.2),
                foregroundColor: config['color'],
                side: BorderSide(
                  color: config['color'].withValues(alpha: 0.4),
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.refresh,
                    size: 18,
                    color: widget.retryAttempts >= widget.maxRetryAttempts
                        ? Colors.grey
                        : config['color'],
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.retryAttempts >= widget.maxRetryAttempts
                        ? 'Max Retries'
                        : 'Try Again',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: widget.retryAttempts >= widget.maxRetryAttempts
                          ? Colors.grey
                          : config['color'],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _getPriorityText(String priority) {
    switch (priority) {
      case 'high':
        return 'CRITICAL ERROR';
      case 'medium':
        return 'RECOVERABLE ERROR';
      default:
        return 'MINOR ISSUE';
    }
  }

  String _formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds;
    if (totalSeconds < 60) {
      return '${totalSeconds}s';
    } else if (totalSeconds < 3600) {
      final minutes = totalSeconds ~/ 60;
      final seconds = totalSeconds % 60;
      return '${minutes}m ${seconds}s';
    } else {
      final hours = totalSeconds ~/ 3600;
      final minutes = (totalSeconds % 3600) ~/ 60;
      return '${hours}h ${minutes}m';
    }
  }
}

// Utility function for animations
double sin(double value) {
  // Basic sine implementation
  return (value % 2) < 1 ? value % 1 : 1 - (value % 1);
}