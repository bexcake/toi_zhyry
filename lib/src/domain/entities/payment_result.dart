class PaymentResult {
  const PaymentResult({
    required this.paymentId,
    required this.subscriptionId,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.amount,
    required this.message,
    required this.processedAt,
  });

  final String paymentId;
  final String subscriptionId;
  final String paymentMethod;
  final String paymentStatus;
  final double amount;
  final String message;
  final DateTime? processedAt;
}
