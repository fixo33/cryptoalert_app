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
        "Triggers on the {interval} chart when {symbol} moves by at least {changePercent}% within {bars} bars",
    'percentage goes up':
        "Triggers on the {interval} chart when {symbol} rises by at least {changePercent}% within {bars} bars",
    'percentage goes down':
        "Triggers on the {interval} chart when {symbol} falls by at least {changePercent}% within {bars} bars"
  },
  'rsi': {
    'cross up':
        "Triggers on the {interval} chart when the {period}-period RSI of {symbol} crosses above {conditionValue}",
    'cross down':
        "Triggers on the {interval} chart when the {period}-period RSI of {symbol} crosses below {conditionValue}",
    'greater than':
        "Triggers on the {interval} chart when the {period}-period RSI of {symbol} is above {conditionValue}",
    'less than':
        "Triggers on the {interval} chart when the {period}-period RSI of {symbol} is below {conditionValue}",
    'upward movement':
        "Triggers on the {interval} chart when the {period}-period RSI of {symbol} increases by {delta} points",
    'downward movement':
        "Triggers on the {interval} chart when the {period}-period RSI of {symbol} decreases by {delta} points"
  },
  'ema': {
    'cross up':
        "Triggers on the {interval} chart when the price of {symbol} crosses above its {period}-period EMA",
    'cross down':
        "Triggers on the {interval} chart when the price of {symbol} crosses below its {period}-period EMA",
    'greater than':
        "Triggers on the {interval} chart when the price of {symbol} is above its {period}-period EMA",
    'less than':
        "Triggers on the {interval} chart when the price of {symbol} is below its {period}-period EMA",
    'upward movement':
        "Triggers on the {interval} chart when {symbol}'s EMA rises by {delta}",
    'downward movement':
        "Triggers on the {interval} chart when {symbol}'s EMA falls by {delta}"
  },
  'volume': {
    'default':
        "Triggers on the {interval} chart when the volume of {symbol} is at least {volumeMultiplier} that of the previous period"
  }
};

// NOTA: Para mostrar los valores numéricos con separador de miles y decimales,
// asegúrate de pasar los valores ya formateados en el parámetro 'params' usando formatNumberHuman.
// Ejemplo: params['conditionValue'] = formatNumberHuman(valor);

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
    if (key == 'symbol') value = value.replaceAll('-', '/');
    formatted = formatted.replaceAll('{$key}', value);
  });
  return formatted;
}
