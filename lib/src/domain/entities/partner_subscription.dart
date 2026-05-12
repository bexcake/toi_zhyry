import 'subscription_plan.dart';

class PartnerSubscription {
  const PartnerSubscription({
    required this.id,
    required this.partnerId,
    required this.partnerCompanyName,
    required this.serviceId,
    required this.serviceName,
    required this.plan,
    required this.status,
    required this.startsAt,
    required this.expiresAt,
    required this.paidAmount,
    required this.paymentMethod,
    required this.paymentId,
    required this.createdAt,
  });

  final String id;
  final String partnerId;
  final String partnerCompanyName;
  final String serviceId;
  final String serviceName;
  final SubscriptionPlan plan;
  final String status;
  final DateTime? startsAt;
  final DateTime? expiresAt;
  final double paidAmount;
  final String paymentMethod;
  final String paymentId;
  final DateTime? createdAt;

  bool get isPending => status.toUpperCase() == 'PENDING';
  bool get isActive => status.toUpperCase() == 'ACTIVE';
}
