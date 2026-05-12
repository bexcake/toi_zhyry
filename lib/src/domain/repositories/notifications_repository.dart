import '../entities/app_notification.dart';
import '../entities/notification_settings.dart';
import '../entities/page_data.dart';

abstract class NotificationsRepository {
  Future<PageData<AppNotification>> getNotifications({bool unreadOnly = false});

  Future<int> getUnreadCount();

  Future<AppNotification> markAsRead(String notificationId);

  Future<void> markAllAsRead();

  Future<NotificationSettings> getSettings();

  Future<NotificationSettings> updateSettings(NotificationSettings settings);
}
