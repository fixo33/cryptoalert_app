import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tradevigil/shared/theme/app_colors.dart';
import 'package:tradevigil/shared/presentation/widgets/futuristic_background.dart';
import 'package:tradevigil/core/service/analytics_service.dart';
import 'package:tradevigil/core/di/injector.dart';
import 'package:tradevigil/core/utils/navigator_service.dart';

class PremiumBenefitsPage extends StatefulWidget {
  final VoidCallback? onUpgrade;
  final String source;

  const PremiumBenefitsPage({
    super.key,
    this.onUpgrade,
    this.source = 'unknown',
  });

  @override
  State<PremiumBenefitsPage> createState() => _PremiumBenefitsPageState();
}

class _PremiumBenefitsPageState extends State<PremiumBenefitsPage> {
  @override
  void initState() {
    super.initState();
    // Log page visit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      sl<AnalyticsService>().logPremiumBenefitsPageVisit(widget.source);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FuturisticBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    children: [
                      _buildHeroSection(),
                      SizedBox(height: 32.h),
                      _buildComparisonTable(),
                      SizedBox(height: 32.h),
                      _buildPremiumFeatures(),
                      SizedBox(height: 32.h),
                      _buildUpgradeButton(),
                      SizedBox(height: 20.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          IconButton(
            onPressed: () => NavigatorService.goBack(),
            icon: Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
              size: 20.sp,
            ),
          ),
          Expanded(
            child: Text(
              'Premium Benefits',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(width: 40.w), // Balance the back button
        ],
      ),
    );
  }

  Widget _buildHeroSection() {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accent.withOpacity(0.2),
            AppColors.accent.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.accent.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.auto_awesome,
            color: AppColors.accent,
            size: 48.sp,
          ),
          SizedBox(height: 16.h),
          Text(
            'Desbloquea el Poder Completo',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            'Accede a análisis ilimitados y funciones exclusivas para traders profesionales',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14.sp,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonTable() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.darkBlue.withOpacity(0.8),
            AppColors.primaryDark.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.accent.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.1),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                topRight: Radius.circular(16.r),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Características',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Gratuito',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Expanded(
                  child: Text(
                    'Premium',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          ..._buildComparisonRows(),
        ],
      ),
    );
  }

  List<Widget> _buildComparisonRows() {
    final features = [
      ('Análisis de gráficos', '10/mes', 'Ilimitados'),
      ('Anuncios', 'Sí', 'No'),
      ('Tiempo de procesamiento', 'Estándar', 'Prioritario'),
      ('Historial de análisis', '30 días', 'Ilimitado'),
      ('Soporte técnico', 'Básico', 'Premium'),
      ('Alertas avanzadas', 'No', 'Sí'),
    ];

    return features.map((feature) => _buildComparisonRow(
      feature.$1,
      feature.$2,
      feature.$3,
    )).toList();
  }

  Widget _buildComparisonRow(String feature, String free, String premium) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              feature,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14.sp,
              ),
            ),
          ),
          Expanded(
            child: _buildFeatureValue(free, false),
          ),
          Expanded(
            child: _buildFeatureValue(premium, true),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureValue(String value, bool isPremium) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isPremium && (value == 'Ilimitados' || value == 'No' || value == 'Prioritario' || value == 'Premium' || value == 'Sí'))
          Icon(
            Icons.check_circle,
            color: AppColors.accent,
            size: 16.sp,
          )
        else if (!isPremium && (value == 'Sí' || value.contains('/')))
          Icon(
            value == 'Sí' ? Icons.cancel : Icons.timelapse,
            color: Colors.orange,
            size: 16.sp,
          )
        else
          Icon(
            Icons.remove_circle_outline,
            color: Colors.white54,
            size: 16.sp,
          ),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              color: isPremium ? AppColors.accent : Colors.white70,
              fontSize: 12.sp,
              fontWeight: isPremium ? FontWeight.w600 : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumFeatures() {
    final features = [
      _PremiumFeature(
        icon: Icons.all_inclusive,
        title: 'Análisis Ilimitados',
        description: 'Analiza todos los gráficos que necesites sin restricciones mensuales',
      ),
      _PremiumFeature(
        icon: Icons.block,
        title: 'Sin Anuncios',
        description: 'Experiencia fluida sin interrupciones publicitarias',
      ),
      _PremiumFeature(
        icon: Icons.flash_on,
        title: 'Procesamiento Prioritario',
        description: 'Tus análisis se procesan con máxima prioridad',
      ),
      _PremiumFeature(
        icon: Icons.history,
        title: 'Historial Extendido',
        description: 'Acceso completo a todo tu historial de análisis',
      ),
      _PremiumFeature(
        icon: Icons.support_agent,
        title: 'Soporte Premium',
        description: 'Atención prioritaria y soporte técnico especializado',
      ),
      _PremiumFeature(
        icon: Icons.notifications_active,
        title: 'Alertas Avanzadas',
        description: 'Configuraciones de alertas más precisas y personalizadas',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Funciones Premium',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16.h),
        ...features.map((feature) => _buildFeatureCard(feature)),
      ],
    );
  }

  Widget _buildFeatureCard(_PremiumFeature feature) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.darkBlue.withOpacity(0.6),
            AppColors.primaryDark.withOpacity(0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: AppColors.accent.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              feature.icon,
              color: AppColors.accent,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  feature.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  feature.description,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpgradeButton() {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.accent, AppColors.accent.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.accent.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            sl<AnalyticsService>().logUpgradeButtonTap(widget.source);
            widget.onUpgrade?.call();
          },
          borderRadius: BorderRadius.circular(16.r),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.star,
                color: Colors.white,
                size: 24.sp,
              ),
              SizedBox(width: 12.w),
              Text(
                'Upgrade a Premium',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumFeature {
  final IconData icon;
  final String title;
  final String description;

  const _PremiumFeature({
    required this.icon,
    required this.title,
    required this.description,
  });
}