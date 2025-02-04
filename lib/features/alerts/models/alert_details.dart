class AlertDetails {
  final String symbol;
  final String interval;
  final String type;
  final String status;
  final String condition;
  final String image; // New image parameter

  AlertDetails({
    required this.symbol,
    required this.interval,
    required this.type,
    required this.status,
    required this.condition,
    required this.image, // New image parameter
  });

  factory AlertDetails.fromMap(Map<String, String> map) {
    return AlertDetails(
      symbol: map['symbol']!,
      interval: map['interval']!,
      type: map['type']!,
      status: map['status']!,
      condition: map['condition']!,
      image: map['image']!, // New image parameter
    );
  }

  Map<String, String> toMap() {
    return {
      'symbol': symbol,
      'interval': interval,
      'type': type,
      'status': status,
      'condition': condition,
      'image': image, // New image parameter
    };
  }
}
