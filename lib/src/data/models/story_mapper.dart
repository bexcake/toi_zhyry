import '../../domain/entities/story_item.dart';
import 'mapper_utils.dart';

class StoryMapper {
  static StoryItem fromJson(Map<String, dynamic> json) {
    return StoryItem(
      id: readString(json['id']),
      serviceId: readString(json['serviceId']),
      serviceName: readString(json['serviceName']),
      partnerId: readString(json['partnerId']),
      partnerCompanyName: readString(json['partnerCompanyName']),
      categoryId: readString(json['categoryId']),
      categoryName: readString(json['categoryName']),
      mediaUrl: readString(json['mediaUrl']),
      mediaType: readString(json['mediaType']),
      caption: readString(json['caption']),
      status: readString(json['status']),
      paidAmount: readDouble(json['paidAmount']),
      paymentMethod: readString(json['paymentMethod']),
      paymentId: readString(json['paymentId']),
      viewsCount: readInt(json['viewsCount']),
      expiresAt: readDateTime(json['expiresAt']),
      createdAt: readDateTime(json['createdAt']),
    );
  }
}
