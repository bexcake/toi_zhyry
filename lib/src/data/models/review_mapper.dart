import '../../domain/entities/review_item.dart';
import 'mapper_utils.dart';

class ReviewMapper {
  static ReviewItem fromJson(Map<String, dynamic> json) {
    return ReviewItem(
      id: readString(json['id']),
      bookingId: readString(json['bookingId']),
      userId: readString(json['userId']),
      userFullName: readString(json['userFullName']),
      serviceId: readString(json['serviceId']),
      serviceName: readString(json['serviceName']),
      partnerId: readString(json['partnerId']),
      partnerCompanyName: readString(json['partnerCompanyName']),
      rating: readInt(json['rating']),
      comment: readString(json['comment']),
      imageUrls: readStringList(json['imageUrls']),
      createdAt: readDateTime(json['createdAt']),
    );
  }

  static List<ReviewItem> fromList(dynamic raw) {
    if (raw is! List) {
      return const [];
    }
    return raw
        .whereType<Map>()
        .map((item) => fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}
