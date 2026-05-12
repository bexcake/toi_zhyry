import '../../core/network/api_client.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/entities/notification_settings.dart';
import '../../domain/entities/page_data.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../models/notification_mapper.dart';
import '../models/notification_settings_mapper.dart';
import '../models/page_mapper.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const NotificationsRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<NotificationSettings> getSettings() async {
    final data =
        await _client.getJson(
              '/api/v1/notifications/settings',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return NotificationSettingsMapper.fromJson(data);
  }

  @override
  Future<PageData<AppNotification>> getNotifications({
    bool unreadOnly = false,
  }) async {
    final path = unreadOnly
        ? '/api/v1/notifications/unread'
        : '/api/v1/notifications';
    final data =
        await _client.getJson(
              path,
              query: const {'page': '0', 'size': '50'},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<AppNotification>(
      data,
      NotificationMapper.fromJson,
    );
  }

  @override
  Future<int> getUnreadCount() async {
    final data =
        await _client.getJson(
              '/api/v1/notifications/unread/count',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return (data['count'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<void> markAllAsRead() async {
    await _client.patchJson(
      '/api/v1/notifications/read-all',
      authMode: AuthMode.required,
    );
  }

  @override
  Future<AppNotification> markAsRead(String notificationId) async {
    final data =
        await _client.patchJson(
              '/api/v1/notifications/$notificationId/read',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return NotificationMapper.fromJson(data);
  }

  @override
  Future<NotificationSettings> updateSettings(
    NotificationSettings settings,
  ) async {
    final data =
        await _client.patchJson(
              '/api/v1/notifications/settings',
              authMode: AuthMode.required,
              body: settings.toPatchJson(),
            )
            as Map<String, dynamic>;
    return NotificationSettingsMapper.fromJson(data);
  }
}
