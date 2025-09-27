import 'package:flutter_test/flutter_test.dart';
import 'package:tradevigil/features/image_analysis/domain/entities/analysis_quota.dart';

void main() {
  final testDate = DateTime(2024, 1, 1);

  group('AnalysisQuota Entity Tests', () {
    test('hasQuotaRemaining returns true when remainingQuota > 0', () {
      final quota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 5,
        remainingQuota: 5,
        resetDate: testDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      expect(quota.hasQuotaRemaining, true);
    });

    test('hasQuotaRemaining returns false when remainingQuota = 0', () {
      final quota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 10,
        remainingQuota: 0,
        resetDate: testDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      expect(quota.hasQuotaRemaining, false);
    });

    test('hasQuotaRemaining returns true when isUnlimited = true', () {
      final quota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 10,
        remainingQuota: 0,
        resetDate: testDate,
        planType: 'premium',
        isUnlimited: true,
      );

      expect(quota.hasQuotaRemaining, true);
    });

    test('premium plan should be unlimited', () {
      final quota = AnalysisQuota(
        totalQuota: 999999,
        usedQuota: 100,
        remainingQuota: 999899,
        resetDate: testDate,
        planType: 'premium',
        isUnlimited: true,
      );

      expect(quota.planType, 'premium');
      expect(quota.isUnlimited, true);
      expect(quota.hasQuotaRemaining, true);
    });

    test('hobby plan should have limited quota', () {
      final quota = AnalysisQuota(
        totalQuota: 10,
        usedQuota: 8,
        remainingQuota: 2,
        resetDate: testDate,
        planType: 'hobby',
        isUnlimited: false,
      );

      expect(quota.planType, 'hobby');
      expect(quota.isUnlimited, false);
      expect(quota.hasQuotaRemaining, true);
    });
  });
}