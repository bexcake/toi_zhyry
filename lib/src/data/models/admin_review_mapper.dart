import '../../domain/entities/admin_review_item.dart';
import 'mapper_utils.dart';

class AdminReviewMapper {
  static AdminReviewItem fromJson(Map<String, dynamic> json) {
    return AdminReviewItem(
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
      isVisible: readBool(json['visible'] ?? json['isVisible']),
    );
  }
}
