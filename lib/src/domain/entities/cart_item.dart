import 'service_item.dart';

class CartItem {
  const CartItem({
    required this.cartItemId,
    required this.service,
    required this.quantity,
    required this.eventDate,
    required this.notes,
    required this.itemTotal,
  });

  final String cartItemId;
  final ServiceItem service;
  final int quantity;
  final String eventDate;
  final String notes;
  final double itemTotal;
}
