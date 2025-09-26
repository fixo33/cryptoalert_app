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
    return AnalysisQuota(
      totalQuota: json['totalQuota'] as int,
      usedQuota: json['usedQuota'] as int,
      remainingQuota: json['remainingQuota'] as int,
      resetDate: DateTime.parse(json['resetDate'] as String),
      planType: json['planType'] as String,
      isUnlimited: json['isUnlimited'] as bool,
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