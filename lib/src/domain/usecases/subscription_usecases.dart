import '../entities/page_data.dart';
import '../entities/partner_subscription.dart';
import '../entities/payment_result.dart';
import '../entities/subscription_plan.dart';
import '../repositories/subscription_repository.dart';

class SubscriptionUseCases {
  const SubscriptionUseCases(this.repository);

  final SubscriptionRepository repository;

  Future<List<SubscriptionPlan>> getAvailablePlans() =>
      repository.getAvailablePlans();

  Future<PartnerSubscription> subscribeServiceToPlan({
    required String serviceId,
    required String planId,
  }) {
    return repository.subscribeServiceToPlan(
      serviceId: serviceId,
      planId: planId,
    );
  }

  Future<PartnerSubscription?> getActiveSubscription(String serviceId) {
    return repository.getActiveSubscription(serviceId);
  }

  Future<PageData<PartnerSubscription>> getSubscriptionHistory({
    int page = 0,
    int size = 20,
  }) {
    return repository.getSubscriptionHistory(page: page, size: size);
  }

  Future<PartnerSubscription> cancelSubscription(String subscriptionId) {
    return repository.cancelSubscription(subscriptionId);
  }
}

class PaymentUseCases {
  const PaymentUseCases(this.repository);

  final PaymentRepository repository;

  Future<PaymentResult> processSubscriptionPayment({
    required String subscriptionId,
    required String paymentMethod,
  }) {
    return repository.processSubscriptionPayment(
      subscriptionId: subscriptionId,
      paymentMethod: paymentMethod,
    );
  }
}
