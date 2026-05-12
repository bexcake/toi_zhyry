import '../../domain/entities/booking_item.dart';
import 'mapper_utils.dart';

class BookingMapper {
  static BookingItem fromJson(Map<String, dynamic> json) {
    return BookingItem(
      id: readString(json['id']),
      serviceId: readString(json['serviceId']),
      serviceName: readString(json['serviceName']),
      serviceCategory: readString(json['serviceCategory']),
      serviceThumbnail: readString(json['serviceThumbnail']),
      partnerId: readString(json['partnerId']),
      partnerCompanyName: readString(json['partnerCompanyName']),
      eventDate: readString(json['eventDate']),
      eventTime: readString(json['eventTime']),
      status: readString(json['status']),
      notes: readString(json['notes']),
      guestsCount: readInt(json['guestsCount']),
      totalPrice: readDouble(json['totalPrice']),
      createdAt: readDateTime(json['createdAt']),
    );
  }

  static List<BookingItem> fromList(dynamic raw) {
    if (raw is! List) {
      return const [];
    }
    return raw
        .whereType<Map>()
        .map((item) => fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
