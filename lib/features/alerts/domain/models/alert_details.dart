import 'package:crypto_alert/features/alerts/domain/enums/alert_enums.dart';

class AlertDetails {
  final String symbol;
  final String interval;
  final AlertType type;
  final String status;
  final String condition;
  final String image;

  AlertDetails({
    required this.symbol,
    required this.interval,
    required this.type,
    required this.status,
    required this.condition,
    required this.image,
  });

  factory AlertDetails.fromMap(Map<String, String> map) {
    return AlertDetails(
      symbol: map['symbol']!,
      interval: map['interval']!,
      type: AlertType.values.firstWhere((e) => e.key == map['type']),
      status: map['status']!,
      condition: map['condition']!,
      image: map['image']!,
    );
  }

  Map<String, String> toMap() {
    return {
      'symbol': symbol,
      'interval': interval,
      'type': type.key,
      'status': status,
      'condition': condition,
      'image': image,
    };
  }
}
