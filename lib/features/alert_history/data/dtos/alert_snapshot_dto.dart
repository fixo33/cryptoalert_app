import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';

class AlertSnapshotDTO {
  final String symbol;
  final String? quoteAsset;
  final String? baseAsset;
  final String brokerName;
  final AlertType alertType;
  final AlertConditionType alertCondition;
  final double conditionValue;
  final double? conditionValue2;
  final double? indicatorValue;
  final String? interval;
  final String? volumeMultiplier;
  final Map<String, dynamic>? additionalData;

  AlertSnapshotDTO({
    required this.symbol,
    this.quoteAsset,
    this.baseAsset,
    required this.brokerName,
    required this.alertType,
    required this.alertCondition,
    required this.conditionValue,
    this.conditionValue2,
    this.indicatorValue,
    this.interval,
    this.volumeMultiplier,
    this.additionalData,
  });

  factory AlertSnapshotDTO.fromJson(Map<String, dynamic> json) {
    return AlertSnapshotDTO(
      symbol: json['symbol'] as String,
      quoteAsset: json['quoteAsset'] as String?,
      baseAsset: json['baseAsset'] as String?,
      brokerName: json['brokerName'] as String,
      alertType: AlertType.values.firstWhere(
        (e) => e.key == json['alertType'],
        orElse: () => AlertType.PRICE,
      ),
      alertCondition: AlertConditionType.values.firstWhere(
        (e) => e.key == json['alertCondition'],
        orElse: () => AlertConditionType.DEFAULT,
      ),
      conditionValue: (json['conditionValue'] as num?)?.toDouble() ?? 0.0,
      conditionValue2: json['conditionValue2'] != null
          ? (json['conditionValue2'] as num).toDouble()
          : null,
      indicatorValue: json['indicatorValue'] != null
          ? (json['indicatorValue'] as num).toDouble()
          : null,
      interval: json['interval'] as String?,
      volumeMultiplier: json['volumeMultiplier'] as String?,
      additionalData: json['additionalData'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'quoteAsset': quoteAsset,
      'baseAsset': baseAsset,
      'brokerName': brokerName,
      'alertType': alertType.key,
      'alertCondition': alertCondition.key,
      'conditionValue': conditionValue,
      'conditionValue2': conditionValue2,
      'indicatorValue': indicatorValue,
      'interval': interval,
      'volumeMultiplier': volumeMultiplier,
      'additionalData': additionalData,
    };
  }

  AlertSnapshotDTO copyWith({
    String? symbol,
    String? quoteAsset,
    String? baseAsset,
    String? brokerName,
    AlertType? alertType,
    AlertConditionType? alertCondition,
    double? conditionValue,
    double? conditionValue2,
    double? indicatorValue,
    String? interval,
    String? volumeMultiplier,
    Map<String, dynamic>? additionalData,
  }) {
    return AlertSnapshotDTO(
      symbol: symbol ?? this.symbol,
      quoteAsset: quoteAsset ?? this.quoteAsset,
      baseAsset: baseAsset ?? this.baseAsset,
      brokerName: brokerName ?? this.brokerName,
      alertType: alertType ?? this.alertType,
      alertCondition: alertCondition ?? this.alertCondition,
      conditionValue: conditionValue ?? this.conditionValue,
      conditionValue2: conditionValue2 ?? this.conditionValue2,
      indicatorValue: indicatorValue ?? this.indicatorValue,
      interval: interval ?? this.interval,
      volumeMultiplier: volumeMultiplier ?? this.volumeMultiplier,
      additionalData: additionalData ?? this.additionalData,
    );
  }
}
