import 'package:tradevigil/features/alert_history/domain/models/alert_history_with_images_dto.dart';

extension AlertHistoryDataExtension on AlertHistoryWithImagesDto {
  /// Combina los datos de alertSnapshot y alert, priorizando los datos de alertSnapshot
  /// cuando estén disponibles.
  Map<String, dynamic> get combinedAlertData {
    final snapshot = alertSnapshot;
    final alert = this.alert;
    return {
      'alertType': snapshot?.alertType ?? alert.alertType,
      'alertCondition': snapshot?.alertCondition ?? alert.alertCondition,
      'symbol': snapshot?.symbol ?? alert.symbol,
      'conditionValue': snapshot?.conditionValue ?? alert.conditionValue,
      'indicatorValue': snapshot?.indicatorValue ?? alert.indicatorValue,
      'volumeMultiplier': snapshot?.volumeMultiplier ?? alert.volumeMultiplier,
      'conditionValue2': snapshot?.conditionValue2 ?? alert.conditionValue2,
      'interval': snapshot?.interval ?? alert.interval,
      'baseImageUrl': alert.baseImageUrl,
    };
  }
}
