import 'package:tradevigil/features/alerts/domain/enums/alert_enums.dart';

const Map<String, Map<String, String>> notificationTemplatesEn = {
  'price': {
    'cross up':
        "Price for {symbol} has crossed up the threshold of {conditionValue}",
    'cross down':
        "Price for {symbol} has crossed down the threshold of {conditionValue}",
    'greater than': "Price for {symbol} is greater than {conditionValue}",
    'less than': "Price for {symbol} is less than {conditionValue}",
    'upward movement':
        "Price for {symbol} is moving upward by {changePercent}% in the last period",
    'downward movement':
        "Price for {symbol} is moving downward by {changePercent}% in the last period"
  },
  'percentage': {
    'percentage change':
        "Percentage change for {symbol} over {bars} bars is {changePercent}%, exceeding the threshold of {conditionValue}%",
    'percentage goes up':
        "Percentage for {symbol} increased by {changePercent}% and exceeded {conditionValue}%",
    'percentage goes down':
        "Percentage for {symbol} decreased by {changePercent}% and fell below {conditionValue}%"
  },
  'rsi': {
    'cross up':
        "RSI for {symbol} has crossed up the threshold of {conditionValue} over {period} periods",
    'cross down':
        "RSI for {symbol} has crossed down the threshold of {conditionValue} over {period} periods",
    'greater than': "RSI for {symbol} is greater than {conditionValue}",
    'less than': "RSI for {symbol} is less than {conditionValue}",
    'upward movement': "RSI for {symbol} increased by {delta} points",
    'downward movement': "RSI for {symbol} decreased by {delta} points"
  },
  'ema': {
    'cross up': "Price for {symbol} has crossed up the EMA ({period} periods)",
    'cross down':
        "Price for {symbol} has crossed down the EMA ({period} periods)",
    'greater than': "Price for {symbol} is above the EMA ({period} periods)",
    'less than': "Price for {symbol} is below the EMA ({period} periods)",
    'upward movement': "EMA for {symbol} increased by {delta}",
    'downward movement': "EMA for {symbol} decreased by {delta}"
  },
  'volume': {
    'default':
        "Current volume for {symbol} is {volumeMultiplier} higher than the previous bar"
  }
};

String formatNotification({
  required String alertType,
  required String condition,
  required Map<String, String> params,
}) {
  // NOTA: Para mostrar los valores numéricos con separador de miles y decimales,
  // asegúrate de pasar los valores ya formateados en el parámetro 'params' usando formatNumberHuman.
  // Ejemplo: params['conditionValue'] = formatNumberHuman(valor);

  if (alertType == AlertType.VOLUME.key) condition = 'default';
  final typeTemplates = notificationTemplatesEn[alertType.toLowerCase()];
  if (typeTemplates == null) return '';
  final template = typeTemplates[condition.toLowerCase()] ?? '';
  if (template.isEmpty) return '';
  var formatted = template;
  params.forEach((key, value) {
    formatted = formatted.replaceAll('{$key}', value);
  });
  return formatted;
}
