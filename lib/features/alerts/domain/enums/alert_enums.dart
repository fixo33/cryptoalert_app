// import 'package:flutter_iconify/flutter_iconify.dart';
import 'package:flutter/material.dart';
import 'package:iconify_flutter/iconify_flutter.dart'; // For Iconify Widget
import 'package:iconify_flutter/icons/material_symbols.dart';
import 'package:iconify_flutter/icons/ph.dart'; // for Non Colorful Icons

enum AlertType {
  PRICE,
  PERCENTAGE,
  VOLUME,
  RSI,
  EMA,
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
    }
  }

  String get label {
    switch (this) {
      case AlertType.PRICE:
        return 'Price';
      case AlertType.PERCENTAGE:
        return 'Percentage';
      case AlertType.VOLUME:
        return 'Volume';
      case AlertType.RSI:
        return 'RSI';
      case AlertType.EMA:
        return 'EMA';
    }
  }
}

enum AlertConditionType {
  CROSS_UP,
  CROSS_DOWN,
  GREATER_THAN,
  LESS_THAN,
  // ENTERING_CHANNEL,
  // EXITING_CHANNEL,
  // UPWARD_MOVEMENT,
  // DOWNWARD_MOVEMENT,
  // UPWARD_PERCENTAGE_MOVEMENT,
  // PERCENTAGE_MOVEMENT,
  PERCENTAGE_CHANGE,
  PERCENTAGE_GOES_UP,
  PERCENTAGE_GOES_DOWN,
  DEFAULT,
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
      // case AlertConditionType.ENTERING_CHANNEL:
      //   return 'entering channel';
      // case AlertConditionType.EXITING_CHANNEL:
      //   return 'exiting channel';
      // case AlertConditionType.UPWARD_MOVEMENT:
      //   return 'upward movement';
      // case AlertConditionType.DOWNWARD_MOVEMENT:
      //   return 'downward movement';
      // case AlertConditionType.UPWARD_PERCENTAGE_MOVEMENT:
      //   return 'upward percentage movement';
      // case AlertConditionType.PERCENTAGE_MOVEMENT:
      //   return 'percentage movement';
      case AlertConditionType.PERCENTAGE_CHANGE:
        return 'percentage change';
      case AlertConditionType.PERCENTAGE_GOES_UP:
        return 'percentage goes up';
      case AlertConditionType.PERCENTAGE_GOES_DOWN:
        return 'percentage goes down';
      case AlertConditionType.DEFAULT:
        return 'default';
    }
  }

  String get label {
    switch (this) {
      case AlertConditionType.CROSS_UP:
        return 'Crossing up';
      case AlertConditionType.CROSS_DOWN:
        return 'Crossing down';
      case AlertConditionType.GREATER_THAN:
        return 'Greater than';
      case AlertConditionType.LESS_THAN:
        return 'Less than';
      // case AlertConditionType.ENTERING_CHANNEL:
      //   return 'Entering channel';
      // case AlertConditionType.EXITING_CHANNEL:
      //   return 'Exiting channel';
      // case AlertConditionType.UPWARD_MOVEMENT:
      //   return 'Upward movement';
      // case AlertConditionType.DOWNWARD_MOVEMENT:
      //   return 'Downward movement';
      // case AlertConditionType.UPWARD_PERCENTAGE_MOVEMENT:
      //   return 'Upward percentage movement';
      case AlertConditionType.PERCENTAGE_CHANGE:
        return 'Percentage change';
      case AlertConditionType.PERCENTAGE_GOES_UP:
        return 'Percentage goes up';
      case AlertConditionType.PERCENTAGE_GOES_DOWN:
        return 'Percentage goes down';
      // case AlertConditionType.PERCENTAGE_MOVEMENT:
      //   return 'Percentage movement';
      case AlertConditionType.DEFAULT:
        return 'Default';
    }
  }
}

enum NotificationType {
  PUSH,
  EMAIL,
  SMS,
  WEBHOOK,
  TELEGRAM,
  SLACK,
}

extension NotificationTypeExtension on NotificationType {
  String get key {
    switch (this) {
      case NotificationType.PUSH:
        return 'push';
      case NotificationType.EMAIL:
        return 'email';
      case NotificationType.SMS:
        return 'sms';
      case NotificationType.WEBHOOK:
        return 'webhook';
      case NotificationType.TELEGRAM:
        return 'telegram';
      case NotificationType.SLACK:
        return 'slack';
    }
  }
}

Map<AlertType, List<AlertConditionType>> alertTypeConditionMap = {
  AlertType.PRICE: AlertConditionType.values
      .where((element) => !([
            AlertConditionType.PERCENTAGE_CHANGE,
            AlertConditionType.PERCENTAGE_GOES_UP,
            AlertConditionType.PERCENTAGE_GOES_DOWN
          ].contains(element)))
      .toList(),
  AlertType.PERCENTAGE: [
    AlertConditionType.PERCENTAGE_CHANGE,
    AlertConditionType.PERCENTAGE_GOES_UP,
    AlertConditionType.PERCENTAGE_GOES_DOWN,
  ],
  AlertType.VOLUME: AlertConditionType.values
      .where((element) => !([
            AlertConditionType.PERCENTAGE_CHANGE,
            AlertConditionType.PERCENTAGE_GOES_UP,
            AlertConditionType.PERCENTAGE_GOES_DOWN
          ].contains(element)))
      .toList(),
  AlertType.RSI: AlertConditionType.values
      .where((element) => !([
            AlertConditionType.PERCENTAGE_CHANGE,
            AlertConditionType.PERCENTAGE_GOES_UP,
            AlertConditionType.PERCENTAGE_GOES_DOWN
          ].contains(element)))
      .toList(),
  AlertType.EMA: AlertConditionType.values
      .where((element) => !([
            AlertConditionType.PERCENTAGE_CHANGE,
            AlertConditionType.PERCENTAGE_GOES_UP,
            AlertConditionType.PERCENTAGE_GOES_DOWN
          ].contains(element)))
      .toList(),
};

extension AlertTypeIcon on AlertType {
  Iconify iconWithColor(Color color, {double? size}) {
    switch (this) {
      case AlertType.PRICE:
      case AlertType.PERCENTAGE:
        return Iconify(MaterialSymbols.candlestick_chart_outline_rounded,
            color: color, size: size);
      case AlertType.VOLUME:
        return Iconify(MaterialSymbols.bar_chart_rounded,
            color: color, size: size);
      case AlertType.RSI:
      case AlertType.EMA:
        return Iconify(Ph.wave_sine_bold, color: color, size: size);
    }
  }
}
