import 'package:intl/intl.dart';

/// Formatea un número con separador de miles y hasta 8 decimales si aplica.
String formatNumberHuman(num? value, {int maxDecimals = 8}) {
  if (value == null) return '';
  final formatter = NumberFormat('#,##0.${'0' * maxDecimals}', 'en_US');
  String formatted = formatter.format(value);
  // Quitar ceros innecesarios al final de los decimales
  if (formatted.contains('.')) {
    formatted = formatted.replaceFirst(RegExp(r'([.,]*0+)(?!.*\d)'), '');
    if (formatted.endsWith('.')) {
      formatted = formatted.substring(0, formatted.length - 1);
    }
  }
  return formatted;
}
