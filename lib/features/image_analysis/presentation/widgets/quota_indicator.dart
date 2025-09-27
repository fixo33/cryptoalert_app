import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';

class QuotaIndicator extends StatelessWidget {
  final AnalysisQuota quota;
  final VoidCallback? onTap;

  const QuotaIndicator({
    super.key,
    required this.quota,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (quota.isUnlimited) {
      return _buildUnlimitedIndicator();
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.darkBlue.withOpacity( 0.8),
              AppColors.primaryDark.withOpacity( 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: _getQuotaColor().withOpacity( 0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            _buildQuotaIcon(),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildQuotaText(),
                  SizedBox(height: 6.h),
                  _buildProgressBar(),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.info_outline,
                color: Colors.white70,
                size: 16.sp,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnlimitedIndicator() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.accent.withOpacity( 0.2),
            AppColors.accent.withOpacity( 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.accent.withOpacity( 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.all_inclusive,
            color: AppColors.accent,
            size: 20.sp,
          ),
          SizedBox(width: 12.w),
          Text(
            'Análisis Ilimitados',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              'PREMIUM',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuotaIcon() {
    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: _getQuotaColor().withOpacity( 0.2),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Icon(
        _getQuotaIcon(),
        color: _getQuotaColor(),
        size: 16.sp,
      ),
    );
  }

  Widget _buildQuotaText() {
    return Row(
      children: [
        Text(
          '${quota.remainingQuota}/${quota.totalQuota}',
          style: TextStyle(
            color: Colors.white,
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(width: 4.w),
        Text(
          'análisis',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12.sp,
          ),
        ),
        if (_isLowQuota())
          Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: 14.sp,
            ),
          ),
      ],
    );
  }

  Widget _buildProgressBar() {
    final progress = quota.totalQuota > 0 ? quota.usedQuota / quota.totalQuota : 0.0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity( 0.2),
                  borderRadius: BorderRadius.circular(2.r),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress.clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: _getQuotaColor(),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _getQuotaStatusText(),
              style: TextStyle(
                color: _getQuotaColor(),
                fontSize: 10.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              'Reset: ${_formatResetDate()}',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 10.sp,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color _getQuotaColor() {
    if (quota.remainingQuota == 0) {
      return Colors.red;
    } else if (_isLowQuota()) {
      return Colors.orange;
    } else {
      return AppColors.accent;
    }
  }

  IconData _getQuotaIcon() {
    if (quota.remainingQuota == 0) {
      return Icons.block;
    } else if (_isLowQuota()) {
      return Icons.warning_amber_rounded;
    } else {
      return Icons.analytics_outlined;
    }
  }

  String _getQuotaStatusText() {
    if (quota.remainingQuota == 0) {
      return 'Límite alcanzado';
    } else if (_isLowQuota()) {
      return 'Cuota baja';
    } else {
      return 'Disponible';
    }
  }

  bool _isLowQuota() {
    return quota.remainingQuota <= (quota.totalQuota * 0.2).round() && quota.remainingQuota > 0;
  }

  String _formatResetDate() {
    final now = DateTime.now();
    final difference = quota.resetDate.difference(now);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'Pronto';
    }
  }
}