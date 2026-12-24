class VerifyTransactionResult {
  const VerifyTransactionResult({
    required this.success,
    required this.status,
    required this.enrolled,
  });

  factory VerifyTransactionResult.fromJson(Map<String, dynamic> json) {
    return VerifyTransactionResult(
      success: json['success'] as bool? ?? false,
      status: json['status'] as String? ?? '',
      enrolled: json['enrolled'] as bool? ?? false,
    );
  }

  final bool success;
  final String status;
  final bool enrolled;
}
