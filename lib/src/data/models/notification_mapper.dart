import '../../domain/entities/app_notification.dart';
import 'mapper_utils.dart';

class NotificationMapper {
  static AppNotification fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: readString(json['id']),
      type: readString(json['type']),
      title: readString(json['title']),
      message: readString(json['message']),
      isRead: readBool(json['isRead']),
      relatedEntityType: readString(json['relatedEntityType']),
      relatedEntityId: readString(json['relatedEntityId']),
      createdAt: readDateTime(json['createdAt']),
      readAt: readDateTime(json['readAt']),
    );
  }
}
