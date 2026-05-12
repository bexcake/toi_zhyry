import '../entities/page_data.dart';
import '../entities/partner_subscription.dart';
import '../entities/payment_result.dart';
import '../entities/subscription_plan.dart';

abstract class SubscriptionRepository {
  Future<List<SubscriptionPlan>> getAvailablePlans();

  Future<PartnerSubscription> subscribeServiceToPlan({
    required String serviceId,
    required String planId,
  });

  Future<PartnerSubscription?> getActiveSubscription(String serviceId);

  Future<PageData<PartnerSubscription>> getSubscriptionHistory({
    int page = 0,
    int size = 20,
  });

  Future<PartnerSubscription> cancelSubscription(String subscriptionId);
}

abstract class PaymentRepository {
  Future<PaymentResult> processSubscriptionPayment({
    required String subscriptionId,
    required String paymentMethod,
  });
}
