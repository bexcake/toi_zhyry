import '../../domain/entities/cart_item.dart';
import '../../domain/entities/cart_snapshot.dart';
import 'mapper_utils.dart';
import 'service_mapper.dart';

class CartMapper {
  static CartItem itemFromJson(Map<String, dynamic> json) {
    return CartItem(
      cartItemId: readString(json['cartItemId']),
      service: ServiceMapper.fromJson(
        Map<String, dynamic>.from(
          json['service'] as Map? ?? <String, dynamic>{},
        ),
      ),
      quantity: readInt(json['quantity']),
      eventDate: readString(json['eventDate']),
      notes: readString(json['notes']),
      itemTotal: readDouble(json['itemTotal']),
    );
  }

  static CartSnapshot fromJson(Map<String, dynamic> json) {
    final items = (json['items'] as List? ?? const [])
        .whereType<Map>()
        .map((item) => itemFromJson(Map<String, dynamic>.from(item)))
        .toList();
    return CartSnapshot(
      items: items,
      totalItems: readInt(json['totalItems']),
      totalPrice: readDouble(json['totalPrice']),
    );
  }
}
