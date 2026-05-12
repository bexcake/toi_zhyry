import '../../domain/entities/partner_subscription.dart';
import 'mapper_utils.dart';
import 'subscription_plan_mapper.dart';

class PartnerSubscriptionMapper {
  static PartnerSubscription fromJson(Map<String, dynamic> json) {
    return PartnerSubscription(
      id: readString(json['id']),
      partnerId: readString(json['partnerId']),
      partnerCompanyName: readString(json['partnerCompanyName']),
      serviceId: readString(json['serviceId']),
      serviceName: readString(json['serviceName']),
      plan: SubscriptionPlanMapper.fromJson(
        Map<String, dynamic>.from(json['plan'] as Map? ?? <String, dynamic>{}),
      ),
      status: readString(json['status']),
      startsAt: readDateTime(json['startsAt']),
      expiresAt: readDateTime(json['expiresAt']),
      paidAmount: readDouble(json['paidAmount']),
      paymentMethod: readString(json['paymentMethod']),
      paymentId: readString(json['paymentId']),
      createdAt: readDateTime(json['createdAt']),
    );
  }
}
