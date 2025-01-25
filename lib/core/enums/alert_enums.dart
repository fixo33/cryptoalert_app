enum AlertType {
  PRICE,
  PERCENTAGE,
  VOLUME,
  RSI,
  EMA,
  // Agregar más tipos de alertas aquí en el futuro
}

extension AlertTypeExtension on AlertType {
  String get key {
    switch (this) {
      case AlertType.PRICE:
        return 'price';
      case AlertType.PERCENTAGE:
        return 'percentage';
      case AlertType.VOLUME:
        return 'volume';
      case AlertType.RSI:
        return 'rsi';
      case AlertType.EMA:
        return 'ema';
      default:
        return '';
    }
  }

  String get label {
    switch (this) {
      case AlertType.PRICE:
        return 'Precio';
      case AlertType.PERCENTAGE:
        return 'Porcentaje';
      case AlertType.VOLUME:
        return 'Volumen';
      case AlertType.RSI:
        return 'RSI';
      case AlertType.EMA:
        return 'EMA';
      default:
        return '';
    }
  }
}

enum AlertConditionType {
  CROSS_UP,
  CROSS_DOWN,
  GREATER_THAN,
  LESS_THAN,
  ENTERING_CHANNEL,
  EXITING_CHANNEL,
  UPWARD_MOVEMENT,
  DOWNWARD_MOVEMENT,
  UPWARD_PERCENTAGE_MOVEMENT,
  PERCENTAGE_MOVEMENT,
}

extension AlertConditionTypeExtension on AlertConditionType {
  String get key {
    switch (this) {
      case AlertConditionType.CROSS_UP:
        return 'cross up';
      case AlertConditionType.CROSS_DOWN:
        return 'cross down';
      case AlertConditionType.GREATER_THAN:
        return 'greater than';
      case AlertConditionType.LESS_THAN:
        return 'less than';
      case AlertConditionType.ENTERING_CHANNEL:
        return 'entering channel';
      case AlertConditionType.EXITING_CHANNEL:
        return 'exiting channel';
      case AlertConditionType.UPWARD_MOVEMENT:
        return 'upward movement';
      case AlertConditionType.DOWNWARD_MOVEMENT:
        return 'downward movement';
      case AlertConditionType.UPWARD_PERCENTAGE_MOVEMENT:
        return 'upward percentage movement';
      case AlertConditionType.PERCENTAGE_MOVEMENT:
        return 'percentage movement';
      default:
        return '';
    }
  }

  String get label {
    switch (this) {
      case AlertConditionType.CROSS_UP:
        return 'Cruzando hacia arriba';
      case AlertConditionType.CROSS_DOWN:
        return 'Cruzando hacia abajo';
      case AlertConditionType.GREATER_THAN:
        return 'Mayor que';
      case AlertConditionType.LESS_THAN:
        return 'Menor que';
      case AlertConditionType.ENTERING_CHANNEL:
        return 'Entrando en el canal';
      case AlertConditionType.EXITING_CHANNEL:
        return 'Saliendo del canal';
      case AlertConditionType.UPWARD_MOVEMENT:
        return 'Movimiento ascendente';
      case AlertConditionType.DOWNWARD_MOVEMENT:
        return 'Movimiento descendente';
      case AlertConditionType.UPWARD_PERCENTAGE_MOVEMENT:
        return 'Movimiento porcentual ascendente';
      case AlertConditionType.PERCENTAGE_MOVEMENT:
        return 'Movimiento porcentual';
      default:
        return '';
    }
  }
}
