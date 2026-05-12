import '../../domain/entities/payment_result.dart';
import 'mapper_utils.dart';

class PaymentResultMapper {
  static PaymentResult fromJson(Map<String, dynamic> json) {
    return PaymentResult(
      paymentId: readString(json['paymentId']),
      subscriptionId: readString(json['subscriptionId']),
      paymentMethod: readString(json['paymentMethod']),
      paymentStatus: readString(json['paymentStatus']),
      amount: readDouble(json['amount']),
      message: readString(json['message']),
      processedAt: readDateTime(json['processedAt']),
    );
  }
}
