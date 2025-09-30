import 'package:equatable/equatable.dart';

class AnalysisQuota extends Equatable {
  final int totalQuota;
  final int usedQuota;
  final int remainingQuota;
  final DateTime resetDate;
  final String planType;
  final bool isUnlimited;

  const AnalysisQuota({
    required this.totalQuota,
    required this.usedQuota,
    required this.remainingQuota,
    required this.resetDate,
    required this.planType,
    required this.isUnlimited,
  });

  @override
  List<Object> get props => [
        totalQuota,
        usedQuota,
        remainingQuota,
        resetDate,
        planType,
        isUnlimited,
      ];

  factory AnalysisQuota.fromJson(Map<String, dynamic> json) {
    // The backend wraps the quota data in a 'quota' field
    final quotaData = json['quota'] ?? json;

    return AnalysisQuota(
      totalQuota: quotaData['quotaLimit'] as int,
      usedQuota: quotaData['quotaUsed'] as int,
      remainingQuota: quotaData['quotaRemaining'] as int,
      resetDate: DateTime.parse(quotaData['resetDate'] as String),
      planType: quotaData['planType'] as String,
      isUnlimited: quotaData['isUnlimited'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalQuota': totalQuota,
      'usedQuota': usedQuota,
      'remainingQuota': remainingQuota,
      'resetDate': resetDate.toIso8601String(),
      'planType': planType,
      'isUnlimited': isUnlimited,
    };
  }

  bool get hasQuotaRemaining => isUnlimited || remainingQuota > 0;
}
