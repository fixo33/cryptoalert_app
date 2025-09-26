enum TechnicalPatternType {
  headShoulders,
  doubleTop,
  doubleBottom,
  triangle,
  flag,
  pennant,
  wedge,
  cupHandle,
  supportResistance,
}

extension TechnicalPatternTypeExtension on TechnicalPatternType {
  String get value {
    switch (this) {
      case TechnicalPatternType.headShoulders:
        return 'HEAD_SHOULDERS';
      case TechnicalPatternType.doubleTop:
        return 'DOUBLE_TOP';
      case TechnicalPatternType.doubleBottom:
        return 'DOUBLE_BOTTOM';
      case TechnicalPatternType.triangle:
        return 'TRIANGLE';
      case TechnicalPatternType.flag:
        return 'FLAG';
      case TechnicalPatternType.pennant:
        return 'PENNANT';
      case TechnicalPatternType.wedge:
        return 'WEDGE';
      case TechnicalPatternType.cupHandle:
        return 'CUP_HANDLE';
      case TechnicalPatternType.supportResistance:
        return 'SUPPORT_RESISTANCE';
    }
  }

  static TechnicalPatternType fromString(String pattern) {
    switch (pattern.toUpperCase()) {
      case 'HEAD_SHOULDERS':
        return TechnicalPatternType.headShoulders;
      case 'DOUBLE_TOP':
        return TechnicalPatternType.doubleTop;
      case 'DOUBLE_BOTTOM':
        return TechnicalPatternType.doubleBottom;
      case 'TRIANGLE':
        return TechnicalPatternType.triangle;
      case 'FLAG':
        return TechnicalPatternType.flag;
      case 'PENNANT':
        return TechnicalPatternType.pennant;
      case 'WEDGE':
        return TechnicalPatternType.wedge;
      case 'CUP_HANDLE':
        return TechnicalPatternType.cupHandle;
      case 'SUPPORT_RESISTANCE':
        return TechnicalPatternType.supportResistance;
      default:
        return TechnicalPatternType.supportResistance;
    }
  }
}