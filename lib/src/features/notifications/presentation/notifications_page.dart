import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, required this.scope});

  final AppScope scope;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _loading = true;
  bool _unreadOnly = false;
  List<AppNotification> _items = const [];
  NotificationSettings? _settings;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final page = await widget.scope.notificationsUseCases.getNotifications(
        unreadOnly: _unreadOnly,
      );
      final settings = await widget.scope.notificationsUseCases.getSettings();
      if (!mounted) {
        return;
      }
      setState(() {
        _items = page.items;
        _settings = settings;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _markAllAsRead() async {
    try {
      await widget.scope.notificationsUseCases.markAllAsRead();
      _load();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _toggleSetting(
    NotificationSettings settings,
    String key,
    bool value,
  ) async {
    NotificationSettings next;
    switch (key) {
      case 'pushEnabled':
        next = settings.copyWith(pushEnabled: value);
        break;
      case 'emailEnabled':
        next = settings.copyWith(emailEnabled: value);
        break;
      case 'smsEnabled':
        next = settings.copyWith(smsEnabled: value);
        break;
      case 'bookingUpdates':
        next = settings.copyWith(bookingUpdates: value);
        break;
      case 'chatMessages':
        next = settings.copyWith(chatMessages: value);
        break;
      case 'promotions':
        next = settings.copyWith(promotions: value);
        break;
      case 'eventReminders':
        next = settings.copyWith(eventReminders: value);
        break;
      default:
        next = settings.copyWith(newBookings: value);
    }
    try {
      final updated = await widget.scope.notificationsUseCases.updateSettings(
        next,
      );
      if (!mounted) {
        return;
      }
      setState(() => _settings = updated);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Уведомления'),
        actions: [
          TextButton(
            onPressed: _markAllAsRead,
            child: const Text('Прочитать все'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            Row(
              children: [
                const Expanded(
                  child: SectionTitle(
                    title: 'Лента событий',
                    subtitle: 'История уведомлений сервиса',
                  ),
                ),
                ChoiceChip(
                  label: Text(_unreadOnly ? 'Непрочитанные' : 'Все'),
                  selected: _unreadOnly,
                  onSelected: (_) {
                    setState(() => _unreadOnly = !_unreadOnly);
                    _load();
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_items.isEmpty)
              const EmptyStateCard(
                icon: Icons.notifications_none_rounded,
                title: 'Уведомлений пока нет',
                message:
                    'Как только сервис пришлет новые события, они появятся здесь.',
              )
            else
              ..._items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ListTile(
                      onTap: item.isRead
                          ? null
                          : () async {
                              await widget.scope.notificationsUseCases
                                  .markAsRead(item.id);
                              _load();
                            },
                      leading: CircleAvatar(
                        backgroundColor: (item.isRead
                            ? const Color(0xFFE9EEF5)
                            : const Color(0x1F00AFAE)),
                        child: Icon(
                          item.isRead
                              ? Icons.drafts_outlined
                              : Icons.notifications_active_outlined,
                          color: item.isRead
                              ? Colors.black54
                              : const Color(0xFF00AFAE),
                        ),
                      ),
                      title: Text(item.title),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${item.message}\n${formatDateTimeLabel(item.createdAt)}',
                        ),
                      ),
                      isThreeLine: true,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            const SectionTitle(
              title: 'Настройки',
              subtitle: 'Каналы и категории уведомлений',
            ),
            const SizedBox(height: 12),
            if (settings != null)
              Card(
                child: Column(
                  children: [
                    _SwitchTile(
                      label: 'Push-уведомления',
                      value: settings.pushEnabled,
                      onChanged: (value) =>
                          _toggleSetting(settings, 'pushEnabled', value),
                    ),
                    _SwitchTile(
                      label: 'Email',
                      value: settings.emailEnabled,
                      onChanged: (value) =>
                          _toggleSetting(settings, 'emailEnabled', value),
                    ),
                    _SwitchTile(
                      label: 'SMS',
                      value: settings.smsEnabled,
                      onChanged: (value) =>
                          _toggleSetting(settings, 'smsEnabled', value),
                    ),
                    _SwitchTile(
                      label: 'Обновления броней',
                      value: settings.bookingUpdates,
                      onChanged: (value) =>
                          _toggleSetting(settings, 'bookingUpdates', value),
                    ),
                    _SwitchTile(
                      label: 'Сообщения в чате',
                      value: settings.chatMessages,
                      onChanged: (value) =>
                          _toggleSetting(settings, 'chatMessages', value),
                    ),
                    _SwitchTile(
                      label: 'Промо и акции',
                      value: settings.promotions,
                      onChanged: (value) =>
                          _toggleSetting(settings, 'promotions', value),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: value,
      title: Text(label),
      onChanged: onChanged,
    );
  }
}
