import 'cart_item.dart';

class CartSnapshot {
  const CartSnapshot({
    required this.items,
    required this.totalItems,
    required this.totalPrice,
  });

  final List<CartItem> items;
  final int totalItems;
  final double totalPrice;
}
