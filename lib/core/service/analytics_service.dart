import 'package:logging/logging.dart';

abstract class AnalyticsService {
  Future<void> logEvent(String eventName, Map<String, dynamic>? parameters);
  Future<void> logAdImpression(String adType, String planType);
  Future<void> logAdCompletion(String adType, String planType, bool successful);
  Future<void> logQuotaLimitReached(String planType, int quotaUsed, int quotaLimit);
  Future<void> logPremiumBenefitsPageVisit(String source);
  Future<void> logUpgradeButtonTap(String source);
  Future<void> logSuccessfulPlanUpgrade(String fromPlan, String toPlan, String source);
}

class DefaultAnalyticsService implements AnalyticsService {
  final Logger _logger = Logger('AnalyticsService');

  @override
  Future<void> logEvent(String eventName, Map<String, dynamic>? parameters) async {
    _logger.info('Event: $eventName, Parameters: $parameters');
  }

  @override
  Future<void> logAdImpression(String adType, String planType) async {
    await logEvent('ad_impression', {
      'ad_type': adType,
      'plan_type': planType,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> logAdCompletion(String adType, String planType, bool successful) async {
    await logEvent('ad_completion', {
      'ad_type': adType,
      'plan_type': planType,
      'successful': successful,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> logQuotaLimitReached(String planType, int quotaUsed, int quotaLimit) async {
    await logEvent('quota_limit_reached', {
      'plan_type': planType,
      'quota_used': quotaUsed,
      'quota_limit': quotaLimit,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> logPremiumBenefitsPageVisit(String source) async {
    await logEvent('premium_benefits_page_visit', {
      'source': source,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> logUpgradeButtonTap(String source) async {
    await logEvent('upgrade_button_tap', {
      'source': source,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<void> logSuccessfulPlanUpgrade(String fromPlan, String toPlan, String source) async {
    await logEvent('plan_upgrade_success', {
      'from_plan': fromPlan,
      'to_plan': toPlan,
      'source': source,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
}

// Firebase Analytics implementation (when firebase_analytics is added to pubspec.yaml)
/*
class FirebaseAnalyticsService implements AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  @override
  Future<void> logEvent(String eventName, Map<String, dynamic>? parameters) async {
    await _analytics.logEvent(
      name: eventName,
      parameters: parameters,
    );
  }

  @override
  Future<void> logAdImpression(String adType, String planType) async {
    await logEvent('ad_impression', {
      'ad_type': adType,
      'plan_type': planType,
    });
  }

  @override
  Future<void> logAdCompletion(String adType, String planType, bool successful) async {
    await logEvent('ad_completion', {
      'ad_type': adType,
      'plan_type': planType,
      'successful': successful,
    });
  }

  @override
  Future<void> logQuotaLimitReached(String planType, int quotaUsed, int quotaLimit) async {
    await logEvent('quota_limit_reached', {
      'plan_type': planType,
      'quota_used': quotaUsed,
      'quota_limit': quotaLimit,
    });
  }

  @override
  Future<void> logPremiumBenefitsPageVisit(String source) async {
    await logEvent('premium_benefits_page_visit', {
      'source': source,
    });
  }

  @override
  Future<void> logUpgradeButtonTap(String source) async {
    await logEvent('upgrade_button_tap', {
      'source': source,
    });
  }

  @override
  Future<void> logSuccessfulPlanUpgrade(String fromPlan, String toPlan, String source) async {
    await logEvent('plan_upgrade_success', {
      'from_plan': fromPlan,
      'to_plan': toPlan,
      'source': source,
    });
  }
}
*/