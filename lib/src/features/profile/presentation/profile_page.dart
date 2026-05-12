import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.scope,
    required this.refreshToken,
    required this.onOpenNotifications,
    required this.onOpenChats,
    required this.onOpenCart,
    this.onOpenBecomePartner,
  });

  final AppScope scope;
  final int refreshToken;
  final Future<void> Function() onOpenNotifications;
  final Future<void> Function({String? partnerId}) onOpenChats;
  final Future<void> Function() onOpenCart;
  final Future<void> Function()? onOpenBecomePartner;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _saving = false;

  Future<void> _editProfile(UserProfile profile) async {
    final firstNameController = TextEditingController(text: profile.firstName);
    final lastNameController = TextEditingController(text: profile.lastName);
    final phoneController = TextEditingController(text: profile.phone);
    final cityController = TextEditingController(text: profile.city);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionTitle(
                    title: 'Редактировать профиль',
                    subtitle: 'Обновите личные данные и контактную информацию.',
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: firstNameController,
                    decoration: const InputDecoration(labelText: 'Имя'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: lastNameController,
                    decoration: const InputDecoration(labelText: 'Фамилия'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(labelText: 'Телефон'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cityController,
                    decoration: const InputDecoration(labelText: 'Город'),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving
                          ? null
                          : () async {
                              setSheetState(() => _saving = true);
                              try {
                                await widget.scope.session.updateProfile(
                                  firstName: firstNameController.text,
                                  lastName: lastNameController.text,
                                  phone: phoneController.text,
                                  city: cityController.text,
                                );
                                if (!mounted || !sheetContext.mounted) {
                                  return;
                                }
                                Navigator.of(sheetContext).pop();
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Профиль обновлен'),
                                  ),
                                );
                              } catch (error) {
                                if (!mounted) {
                                  return;
                                }
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(content: Text('$error')),
                                );
                              } finally {
                                if (mounted) {
                                  setSheetState(() => _saving = false);
                                }
                              }
                            },
                      child: Text(_saving ? 'Сохраняем...' : 'Сохранить'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _roleLabel(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return 'Администратор';
      case 'PARTNER':
        return 'Партнер';
      default:
        return 'Заказчик';
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.scope.session.profile;
    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final role = profile.role.toUpperCase();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppPalette.teal.withValues(alpha: 0.14),
                      child: Text(
                        profile.initials,
                        style: const TextStyle(
                          color: AppPalette.teal,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.fullName.isNotEmpty
                                ? profile.fullName
                                : profile.email,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            profile.email,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    MetaBadge(
                      icon: Icons.location_city_rounded,
                      label: profile.city,
                    ),
                    MetaBadge(icon: Icons.phone_rounded, label: profile.phone),
                    MetaBadge(
                      icon: Icons.verified_rounded,
                      label: profile.emailVerified
                          ? 'Email подтвержден'
                          : 'Email не подтвержден',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _editProfile(profile),
                    icon: const Icon(Icons.edit_rounded),
                    label: const Text('Редактировать'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        if (role == 'USER' && widget.onOpenBecomePartner != null) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: widget.onOpenBecomePartner,
              icon: const Icon(Icons.workspace_premium_outlined),
              label: const Text('Стать партнером'),
            ),
          ),
          const SizedBox(height: 18),
        ],
        const SectionTitle(
          title: 'Быстрые действия',
          subtitle: 'Ключевые сценарии сервиса в одном месте.',
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                _ActionTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Уведомления',
                  subtitle: 'История событий и настройки каналов',
                  onTap: widget.onOpenNotifications,
                ),
                const Divider(height: 24),
                _ActionTile(
                  icon: Icons.forum_outlined,
                  title: 'Чаты',
                  subtitle: 'Диалоги с партнерами и клиентами',
                  onTap: () => widget.onOpenChats(),
                ),
                const Divider(height: 24),
                _ActionTile(
                  icon: Icons.shopping_bag_outlined,
                  title: 'Корзина',
                  subtitle: 'Подготовленные к заказу услуги',
                  onTap: widget.onOpenCart,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const SectionTitle(
          title: 'Аккаунт',
          subtitle: 'Основная информация о вашем профиле и правах доступа.',
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                _ProfileRow(label: 'Роль', value: _roleLabel(profile.role)),
                const Divider(height: 24),
                _ProfileRow(
                  label: 'Профиль заполнен',
                  value: profile.profileCompleted ? 'Да' : 'Нет',
                ),
                const Divider(height: 24),
                _ProfileRow(label: 'Город', value: profile.city),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: widget.scope.session.logout,
          style: ElevatedButton.styleFrom(backgroundColor: AppPalette.danger),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Выйти из аккаунта'),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppPalette.teal.withValues(alpha: 0.12),
            child: Icon(icon, color: AppPalette.teal),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.black54),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
          ),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
