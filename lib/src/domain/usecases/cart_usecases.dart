import '../entities/cart_snapshot.dart';
import '../repositories/cart_repository.dart';

class CartUseCases {
  const CartUseCases(this.repository);

  final CartRepository repository;

  Future<CartSnapshot> getCart() => repository.getCart();

  Future<void> add({
    required String serviceId,
    required DateTime eventDate,
    required int quantity,
    String? notes,
  }) {
    return repository.add(
      serviceId: serviceId,
      eventDate: eventDate,
      quantity: quantity,
      notes: notes,
    );
  }

  Future<void> removeItem(String cartItemId) =>
      repository.removeItem(cartItemId);

  Future<void> clear() => repository.clear();
}
