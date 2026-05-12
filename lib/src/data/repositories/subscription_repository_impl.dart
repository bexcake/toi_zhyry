import '../../core/error/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/page_data.dart';
import '../../domain/entities/partner_subscription.dart';
import '../../domain/entities/payment_result.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../models/page_mapper.dart';
import '../models/partner_subscription_mapper.dart';
import '../models/payment_result_mapper.dart';
import '../models/subscription_plan_mapper.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  const SubscriptionRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<PartnerSubscription> cancelSubscription(String subscriptionId) async {
    final data =
        await _client.postJson(
              '/api/v1/partner/subscriptions/$subscriptionId/cancel',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PartnerSubscriptionMapper.fromJson(data);
  }

  @override
  Future<PartnerSubscription?> getActiveSubscription(String serviceId) async {
    try {
      final data =
          await _client.getJson(
                '/api/v1/partner/subscriptions/services/$serviceId/active',
                authMode: AuthMode.required,
              )
              as Map<String, dynamic>;
      return PartnerSubscriptionMapper.fromJson(data);
    } on AppException catch (error) {
      if (error.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<List<SubscriptionPlan>> getAvailablePlans() async {
    final data =
        await _client.getJson(
              '/api/v1/subscription-plans',
              authMode: AuthMode.required,
            )
            as List<dynamic>;
    return data
        .whereType<Map>()
        .map(
          (item) =>
              SubscriptionPlanMapper.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
  }

  @override
  Future<PageData<PartnerSubscription>> getSubscriptionHistory({
    int page = 0,
    int size = 20,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/partner/subscriptions/history',
              query: {'page': '$page', 'size': '$size'},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<PartnerSubscription>(
      data,
      PartnerSubscriptionMapper.fromJson,
    );
  }

  @override
  Future<PartnerSubscription> subscribeServiceToPlan({
    required String serviceId,
    required String planId,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/partner/subscriptions/services/$serviceId/plans/$planId',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PartnerSubscriptionMapper.fromJson(data);
  }
}

class PaymentRepositoryImpl implements PaymentRepository {
  const PaymentRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<PaymentResult> processSubscriptionPayment({
    required String subscriptionId,
    required String paymentMethod,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/payments',
              authMode: AuthMode.required,
              body: {
                'subscriptionId': subscriptionId,
                'paymentMethod': paymentMethod,
              },
            )
            as Map<String, dynamic>;
    return PaymentResultMapper.fromJson(data);
  }
}
