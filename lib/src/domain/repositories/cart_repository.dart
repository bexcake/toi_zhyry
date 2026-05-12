import '../entities/cart_snapshot.dart';

abstract class CartRepository {
  Future<CartSnapshot> getCart();

  Future<void> add({
    required String serviceId,
    required DateTime eventDate,
    required int quantity,
    String? notes,
  });

  Future<void> removeItem(String cartItemId);

  Future<void> clear();
}
