class PurchaseDto {
  final String purchaseToken;
  final String userId;
  final String planId;
  final double amount;
  final String paymentMethod;
  final String? orderId;
  final String? priceCurrencyCode;
  final bool? autoRenewing;
  final String? expiryTimeMillis; // Fecha de expiración en milisegundos
  final String? subscriptionId; // trader_plan, pro_plan
  final String? periodId; // monthly-trader-plan, etc.

  PurchaseDto({
    required this.purchaseToken,
    required this.userId,
    required this.planId,
    required this.amount,
    required this.paymentMethod,
    this.orderId,
    this.priceCurrencyCode,
    this.autoRenewing,
    this.expiryTimeMillis,
    this.subscriptionId,
    this.periodId,
  });

  factory PurchaseDto.fromJson(Map<String, dynamic> json) {
    return PurchaseDto(
      purchaseToken: json['purchaseToken'] as String,
      userId: json['userId'] as String,
      planId: json['planId'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['paymentMethod'] as String,
      orderId: json['orderId'] as String?,
      priceCurrencyCode: json['priceCurrencyCode'] as String?,
      autoRenewing: json['autoRenewing'] as bool?,
      expiryTimeMillis: json['expiryTimeMillis'] as String?,
      subscriptionId: json['subscriptionId'] as String?,
      periodId: json['periodId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'purchaseToken': purchaseToken,
      'userId': userId,
      'planId': planId,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'orderId': orderId,
      'priceCurrencyCode': priceCurrencyCode,
      'autoRenewing': autoRenewing,
      'expiryTimeMillis': expiryTimeMillis,
      'subscriptionId': subscriptionId,
      'periodId': periodId,
    };
  }
}
