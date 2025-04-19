class AlertLimitStatusDto {
  final int alertLimit;
  final int alertsUsed;
  final int alertsRemaining;
  final Period period;

  AlertLimitStatusDto({
    required this.alertLimit,
    required this.alertsUsed,
    required this.alertsRemaining,
    required this.period,
  });

  factory AlertLimitStatusDto.fromJson(Map<String, dynamic> json) {
    return AlertLimitStatusDto(
      alertLimit: json['alertLimit'],
      alertsUsed: json['alertsUsed'],
      alertsRemaining: json['alertsRemaining'],
      period: Period.fromJson(json['period']),
    );
  }
}

class Period {
  final DateTime from;
  final DateTime to;

  Period({required this.from, required this.to});

  factory Period.fromJson(Map<String, dynamic> json) {
    return Period(
      from: DateTime.parse(json['from']),
      to: DateTime.parse(json['to']),
    );
  }
}
