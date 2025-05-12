import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';

const Map<String, Map<String, String>> activeTemplatesEn = {
  'price': {
    'cross up': "Triggers when {symbol}'s price rises above {conditionValue}",
    'cross down': "Triggers when {symbol}'s price falls below {conditionValue}",
    'greater than': "Triggers when {symbol}'s price exceeds {conditionValue}",
    'less than': "Triggers when {symbol}'s price drops below {conditionValue}",
    'upward movement':
        "Triggers when {symbol}'s price increases by {changePercent}% in the last period",
    'downward movement':
        "Triggers when {symbol}'s price decreases by {changePercent}% in the last period"
  },
  'percentage': {
    'percentage change':
        "Triggers if in {bars} bars {symbol} changes by {changePercent}%",
    'percentage goes up': "Triggers if {symbol} increases by {changePercent}%",
    'percentage goes down': "Triggers if {symbol} decreases by {changePercent}%"
  },
  'rsi': {
    'cross up':
        "Triggers when {symbol}'s RSI rises above {conditionValue} over {period} periods",
    'cross down':
        "Triggers when {symbol}'s RSI falls below {conditionValue} over {period} periods",
    'greater than': "Triggers when {symbol}'s RSI exceeds {conditionValue}",
    'less than': "Triggers when {symbol}'s RSI drops below {conditionValue}",
    'upward movement':
        "Triggers when {symbol}'s RSI increases by {delta} points",
    'downward movement':
        "Triggers when {symbol}'s RSI decreases by {delta} points"
  },
  'ema': {
    'cross up':
        "Triggers when {symbol}'s price crosses above the EMA ({period} periods)",
    'cross down':
        "Triggers when {symbol}'s price crosses below the EMA ({period} periods)",
    'greater than':
        "Triggers when {symbol}'s price is above the EMA ({period} periods)",
    'less than':
        "Triggers when {symbol}'s price is below the EMA ({period} periods)",
    'upward movement': "Triggers when {symbol}'s EMA rises by {delta}",
    'downward movement': "Triggers when {symbol}'s EMA falls by {delta}"
  },
  'volume': {
    'default':
        "Triggers when {symbol}'s volume is {volumeMultiplier} times higher than the previous bar"
  }
};

String formatActiveCondition({
  required String alertType,
  required String condition,
  required Map<String, String> params,
}) {
  if (alertType == AlertType.VOLUME.key) condition = 'default';
  final typeTemplates = activeTemplatesEn[alertType.toLowerCase()];
  if (typeTemplates == null) return '';
  final template = typeTemplates[condition.toLowerCase()] ?? '';
  if (template.isEmpty) return '';
  var formatted = template;
  params.forEach((key, value) {
    formatted = formatted.replaceAll('{$key}', value);
  });
  return formatted;
}
