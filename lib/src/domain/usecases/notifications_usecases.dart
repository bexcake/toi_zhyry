import '../entities/app_notification.dart';
import '../entities/notification_settings.dart';
import '../entities/page_data.dart';
import '../repositories/notifications_repository.dart';

class NotificationsUseCases {
  const NotificationsUseCases(this.repository);

  final NotificationsRepository repository;

  Future<PageData<AppNotification>> getNotifications({
    bool unreadOnly = false,
  }) {
    return repository.getNotifications(unreadOnly: unreadOnly);
  }

  Future<int> getUnreadCount() => repository.getUnreadCount();

  Future<AppNotification> markAsRead(String notificationId) =>
      repository.markAsRead(notificationId);

  Future<void> markAllAsRead() => repository.markAllAsRead();

  Future<NotificationSettings> getSettings() => repository.getSettings();

  Future<NotificationSettings> updateSettings(NotificationSettings settings) {
    return repository.updateSettings(settings);
  }
}
