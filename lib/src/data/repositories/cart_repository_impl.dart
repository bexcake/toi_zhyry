import '../../core/network/api_client.dart';
import '../../domain/entities/cart_snapshot.dart';
import '../../domain/repositories/cart_repository.dart';
import '../models/cart_mapper.dart';

class CartRepositoryImpl implements CartRepository {
  const CartRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<void> add({
    required String serviceId,
    required DateTime eventDate,
    required int quantity,
    String? notes,
  }) async {
    await _client.postJson(
      '/api/v1/cart',
      authMode: AuthMode.required,
      body: {
        'serviceId': serviceId,
        'eventDate': eventDate.toIso8601String().split('T').first,
        'quantity': quantity,
        'notes': notes?.trim().isEmpty == true ? null : notes?.trim(),
      },
    );
  }

  @override
  Future<void> clear() async {
    await _client.deleteJson('/api/v1/cart', authMode: AuthMode.required);
  }

  @override
  Future<CartSnapshot> getCart() async {
    final data =
        await _client.getJson('/api/v1/cart', authMode: AuthMode.required)
            as Map<String, dynamic>;
    return CartMapper.fromJson(data);
  }

  @override
  Future<void> removeItem(String cartItemId) async {
    await _client.deleteJson(
      '/api/v1/cart/item/$cartItemId',
      authMode: AuthMode.required,
    );
  }
}
