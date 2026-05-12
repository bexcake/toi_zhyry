import '../../domain/entities/notification_settings.dart';
import 'mapper_utils.dart';

class NotificationSettingsMapper {
  static NotificationSettings fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      pushEnabled: readBool(json['pushEnabled']),
      emailEnabled: readBool(json['emailEnabled']),
      smsEnabled: readBool(json['smsEnabled']),
      bookingUpdates: readBool(json['bookingUpdates']),
      chatMessages: readBool(json['chatMessages']),
      promotions: readBool(json['promotions']),
      eventReminders: readBool(json['eventReminders']),
      newBookings: readBool(json['newBookings']),
    );
  }
}
