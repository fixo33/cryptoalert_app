enum ChartAnalysisType {
  technical,
  wyckoff,
  smartMoney,
  comprehensive,
}

extension ChartAnalysisTypeExtension on ChartAnalysisType {
  String get value {
    switch (this) {
      case ChartAnalysisType.technical:
        return 'TECHNICAL';
      case ChartAnalysisType.wyckoff:
        return 'WYCKOFF';
      case ChartAnalysisType.smartMoney:
        return 'SMART_MONEY';
      case ChartAnalysisType.comprehensive:
        return 'COMPREHENSIVE';
    }
  }

  String get displayName {
    switch (this) {
      case ChartAnalysisType.technical:
        return 'Technical';
      case ChartAnalysisType.wyckoff:
        return 'Wyckoff';
      case ChartAnalysisType.smartMoney:
        return 'Smart Money';
      case ChartAnalysisType.comprehensive:
        return 'Comprehensive';
    }
  }

  static ChartAnalysisType fromString(String type) {
    switch (type.toUpperCase()) {
      case 'TECHNICAL':
        return ChartAnalysisType.technical;
      case 'WYCKOFF':
        return ChartAnalysisType.wyckoff;
      case 'SMART_MONEY':
        return ChartAnalysisType.smartMoney;
      case 'COMPREHENSIVE':
        return ChartAnalysisType.comprehensive;
      default:
        return ChartAnalysisType.technical;
    }
  }
}