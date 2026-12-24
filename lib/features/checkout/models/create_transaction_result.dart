class CreateTransactionResult {
  const CreateTransactionResult({
    required this.transactionId,
    required this.orderId,
    required this.currency,
    required this.keyId,
    required this.finalAmount,
  });

  factory CreateTransactionResult.fromJson(Map<String, dynamic> json) {
    return CreateTransactionResult(
      transactionId: json['transactionId'] as String,
      orderId: json['orderId'] as String,
      currency: json['currency'] as String,
      keyId: json['keyId'] as String,
      // In the smallest currency unit (paise for INR).
      finalAmount: (json['finalAmount'] as num).toInt(),
    );
  }

  final String transactionId;
  final String orderId;
  final String currency;
  final String keyId;
  final int finalAmount;
}
