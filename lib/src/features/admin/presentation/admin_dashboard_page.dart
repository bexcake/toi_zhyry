import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({
    super.key,
    required this.scope,
    required this.refreshToken,
  });

  final AppScope scope;
  final int refreshToken;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _tabIndex = 0;
  bool _loading = true;
  UserStatistics? _statistics;
  List<AdminUserItem> _users = const [];
  List<PartnerApplication> _pendingPartners = const [];
  List<ServiceItem> _services = const [];
  List<ServiceItem> _pendingServices = const [];
  List<ServiceCategory> _categories = const [];
  List<SubscriptionPlan> _plans = const [];
  List<AdminReviewItem> _reviews = const [];
  List<StoryItem> _stories = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant AdminDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final statistics = await widget.scope.adminUsersUseCases.getStatistics();
      final usersPage = await widget.scope.adminUsersUseCases.getUsers(
        size: 50,
      );
      final pendingPartners = await widget.scope.adminPartnersUseCases
          .getPendingPartners();
      final servicesPage = await widget.scope.adminServicesUseCases.getServices(
        size: 50,
      );
      final pendingServices = await widget.scope.adminServicesUseCases
          .getPendingServices();
      final categories = await widget.scope.adminCategoriesUseCases
          .getCategories();
      final plans = await widget.scope.adminSubscriptionPlansUseCases
          .listPlans();
      final reviewsPage = await widget.scope.adminReviewsUseCases.getReviews(
        size: 50,
      );
      final storiesPage = await widget.scope.adminStoriesUseCases.getStories(
        size: 50,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _statistics = statistics;
        _users = usersPage.items;
        _pendingPartners = pendingPartners;
        _services = servicesPage.items;
        _pendingServices = pendingServices;
        _categories = categories;
        _plans = plans;
        _reviews = reviewsPage.items;
        _stories = storiesPage.items;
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

  Future<void> _showCreateUserDialog() async {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final phoneController = TextEditingController();
    final cityController = TextEditingController();
    AppUserRole role = AppUserRole.user;
    bool emailVerified = false;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Новый пользователь'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passwordController,
                      decoration: const InputDecoration(labelText: 'Пароль'),
                    ),
                    const SizedBox(height: 12),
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
                    const SizedBox(height: 12),
                    DropdownButtonFormField<AppUserRole>(
                      value: role,
                      items: AppUserRole.values
                          .map(
                            (item) => DropdownMenuItem(
                              value: item,
                              child: Text(item.apiValue),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => role = value ?? role,
                      decoration: const InputDecoration(labelText: 'Роль'),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      value: emailVerified,
                      onChanged: (value) =>
                          setDialogState(() => emailVerified = value),
                      title: const Text('Email подтвержден'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      await widget.scope.adminUsersUseCases.createUser(
                        email: emailController.text,
                        password: passwordController.text,
                        firstName: firstNameController.text,
                        lastName: lastNameController.text,
                        phone: phoneController.text,
                        city: cityController.text,
                        role: role,
                        emailVerified: emailVerified,
                      );
                      if (!mounted || !context.mounted) {
                        return;
                      }
                      Navigator.of(context).pop();
                      await _load();
                    } catch (error) {
                      if (!mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(
                        this.context,
                      ).showSnackBar(SnackBar(content: Text('$error')));
                    }
                  },
                  child: const Text('Создать'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _changeUserRole(AdminUserItem user) async {
    AppUserRole role = appUserRoleFromString(user.role);
    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Изменить роль'),
          content: DropdownButtonFormField<AppUserRole>(
            value: role,
            items: AppUserRole.values
                .map(
                  (item) =>
                      DropdownMenuItem(value: item, child: Text(item.apiValue)),
                )
                .toList(),
            onChanged: (value) => role = value ?? role,
            decoration: const InputDecoration(labelText: 'Роль'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await widget.scope.adminUsersUseCases.setUserRole(
                    user.id,
                    role,
                  );
                  if (!mounted || !context.mounted) {
                    return;
                  }
                  Navigator.of(context).pop();
                  await _load();
                } catch (error) {
                  if (!mounted) {
                    return;
                  }
                  ScaffoldMessenger.of(
                    this.context,
                  ).showSnackBar(SnackBar(content: Text('$error')));
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _reviewPartner(
    PartnerApplication application, {
    required bool approved,
  }) async {
    final reasonController = TextEditingController();
    bool submitting = false;
    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(approved ? 'Одобрить партнера' : 'Отклонить заявку'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${application.userFullName.isNotEmpty ? application.userFullName : application.userEmail}\nБИН: ${application.bin}',
                  ),
                  if (!approved) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: reasonController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Причина отклонения',
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          setDialogState(() => submitting = true);
                          try {
                            await widget.scope.adminPartnersUseCases
                                .reviewPartnerApplication(
                                  application.id,
                                  approved: approved,
                                  rejectionReason: reasonController.text,
                                );
                            if (!mounted || !context.mounted) {
                              return;
                            }
                            Navigator.of(context).pop();
                            await _load();
                          } catch (error) {
                            if (!mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(
                              this.context,
                            ).showSnackBar(SnackBar(content: Text('$error')));
                          }
                        },
                  child: Text(approved ? 'Одобрить' : 'Отклонить'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _reviewService(
    ServiceItem service, {
    required bool approved,
  }) async {
    final reasonController = TextEditingController();
    bool submitting = false;
    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(approved ? 'Одобрить услугу' : 'Отклонить услугу'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(service.name),
                  if (!approved) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: reasonController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Причина отклонения',
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          setDialogState(() => submitting = true);
                          try {
                            await widget.scope.adminServicesUseCases
                                .setApprovalStatus(
                                  service.id,
                                  isApproved: approved,
                                  rejectionReason: reasonController.text,
                                );
                            if (!mounted || !context.mounted) {
                              return;
                            }
                            Navigator.of(context).pop();
                            await _load();
                          } catch (error) {
                            if (!mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(
                              this.context,
                            ).showSnackBar(SnackBar(content: Text('$error')));
                          }
                        },
                  child: Text(approved ? 'Одобрить' : 'Отклонить'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showPlanEditor([SubscriptionPlan? plan]) async {
    final nameController = TextEditingController(text: plan?.name ?? '');
    final slugController = TextEditingController(text: plan?.slug ?? '');
    final descriptionController = TextEditingController(
      text: plan?.description ?? '',
    );
    final priceController = TextEditingController(
      text: plan == null ? '' : plan.price.toString(),
    );
    final durationController = TextEditingController(
      text: plan == null ? '' : '${plan.durationDays}',
    );
    final displayOrderController = TextEditingController(
      text: plan == null ? '0' : '${plan.displayOrder}',
    );
    bool isFree = plan?.isFree ?? false;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                plan == null ? 'Новый тариф' : 'Редактирование тарифа',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Название'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: slugController,
                      enabled: plan == null,
                      decoration: const InputDecoration(labelText: 'Slug'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Описание'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Цена'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: durationController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Длительность (дни)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: displayOrderController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Порядок отображения',
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      value: isFree,
                      onChanged: (value) =>
                          setDialogState(() => isFree = value),
                      title: const Text('Бесплатный тариф'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Отмена'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      if (plan == null) {
                        await widget.scope.adminSubscriptionPlansUseCases
                            .createPlan(
                              name: nameController.text,
                              slug: slugController.text,
                              description: descriptionController.text,
                              price: double.tryParse(priceController.text) ?? 0,
                              durationDays:
                                  int.tryParse(durationController.text) ?? 0,
                              isFree: isFree,
                              displayOrder:
                                  int.tryParse(displayOrderController.text) ??
                                  0,
                            );
                      } else {
                        await widget.scope.adminSubscriptionPlansUseCases
                            .updatePlan(
                              planId: plan.id,
                              name: nameController.text,
                              description: descriptionController.text,
                              price: double.tryParse(priceController.text) ?? 0,
                              durationDays:
                                  int.tryParse(durationController.text) ?? 0,
                              isFree: isFree,
                              displayOrder:
                                  int.tryParse(displayOrderController.text) ??
                                  0,
                            );
                      }
                      if (!mounted || !context.mounted) {
                        return;
                      }
                      Navigator.of(context).pop();
                      await _load();
                    } catch (error) {
                      if (!mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(
                        this.context,
                      ).showSnackBar(SnackBar(content: Text('$error')));
                    }
                  },
                  child: const Text('Сохранить'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showCategoryEditor([ServiceCategory? category]) async {
    final nameRuController = TextEditingController(
      text: category?.nameRu ?? '',
    );
    final nameKzController = TextEditingController(
      text: category?.nameKz ?? '',
    );
    final slugController = TextEditingController(text: category?.slug ?? '');
    final descriptionController = TextEditingController(
      text: category?.description ?? '',
    );
    final iconController = TextEditingController(text: category?.icon ?? '');
    final displayOrderController = TextEditingController(text: '0');

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            category == null ? 'Новая категория' : 'Редактирование категории',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameRuController,
                  decoration: const InputDecoration(labelText: 'Название (RU)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameKzController,
                  decoration: const InputDecoration(labelText: 'Название (KZ)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: slugController,
                  decoration: const InputDecoration(labelText: 'Slug'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Описание'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: iconController,
                  decoration: const InputDecoration(labelText: 'Иконка'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: displayOrderController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Порядок отображения',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  if (category == null) {
                    await widget.scope.adminCategoriesUseCases.createCategory(
                      nameRu: nameRuController.text,
                      nameKz: nameKzController.text,
                      slug: slugController.text,
                      description: descriptionController.text,
                      icon: iconController.text,
                      displayOrder:
                          int.tryParse(displayOrderController.text) ?? 0,
                    );
                  } else {
                    await widget.scope.adminCategoriesUseCases.updateCategory(
                      categoryId: category.id,
                      nameRu: nameRuController.text,
                      nameKz: nameKzController.text,
                      slug: slugController.text,
                      description: descriptionController.text,
                      icon: iconController.text,
                      displayOrder:
                          int.tryParse(displayOrderController.text) ?? 0,
                    );
                  }
                  if (!mounted || !context.mounted) {
                    return;
                  }
                  Navigator.of(context).pop();
                  await _load();
                } catch (error) {
                  if (!mounted) {
                    return;
                  }
                  ScaffoldMessenger.of(
                    this.context,
                  ).showSnackBar(SnackBar(content: Text('$error')));
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }

  String _roleLabel(String role) {
    switch (role.toUpperCase()) {
      case 'ADMIN':
        return 'ADMIN';
      case 'PARTNER':
        return 'PARTNER';
      default:
        return 'USER';
    }
  }

  Widget _buildUsersTab() {
    final stats = _statistics;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        SectionTitle(
          title: 'Пользователи',
          subtitle: 'Управление ролями и статусами доступа',
          action: ElevatedButton.icon(
            onPressed: _showCreateUserDialog,
            icon: const Icon(Icons.person_add_alt_1_rounded),
            label: const Text('Создать'),
          ),
        ),
        const SizedBox(height: 16),
        if (stats != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _StatPill(label: 'Всего', value: '${stats.totalUsers}'),
                  _StatPill(label: 'USER', value: '${stats.userRoleCount}'),
                  _StatPill(
                    label: 'PARTNER',
                    value: '${stats.partnerRoleCount}',
                  ),
                  _StatPill(label: 'ADMIN', value: '${stats.adminRoleCount}'),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        ..._users.map(
          (user) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: ListTile(
                title: Text(user.email),
                subtitle: Text('${user.fullName} • ${_roleLabel(user.role)}'),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'role') {
                      await _changeUserRole(user);
                    } else {
                      await widget.scope.adminUsersUseCases.setActiveStatus(
                        user.id,
                        !user.isActive,
                      );
                      if (!mounted) {
                        return;
                      }
                      await _load();
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'role',
                      child: Text('Изменить роль'),
                    ),
                    PopupMenuItem(
                      value: 'active',
                      child: Text(
                        user.isActive ? 'Деактивировать' : 'Активировать',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPartnersTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        SectionTitle(
          title: 'Заявки партнеров',
          subtitle: 'Одобрение и отклонение партнерских заявок',
        ),
        const SizedBox(height: 16),
        if (_pendingPartners.isEmpty)
          const EmptyStateCard(
            icon: Icons.verified_user_outlined,
            title: 'Новых заявок нет',
            message:
                'Когда поступят новые запросы на роль партнера, они появятся здесь.',
          )
        else
          ..._pendingPartners.map(
            (application) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        application.userFullName.isNotEmpty
                            ? application.userFullName
                            : application.userEmail,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text('Email: ${application.userEmail}'),
                      const SizedBox(height: 4),
                      Text('БИН: ${application.bin}'),
                      const SizedBox(height: 4),
                      Text(
                        'Подана: ${formatDateTimeLabel(application.createdAt)}',
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  _reviewPartner(application, approved: false),
                              child: const Text('Отклонить'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () =>
                                  _reviewPartner(application, approved: true),
                              child: const Text('Одобрить'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildServicesTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        SectionTitle(
          title: 'Модерация услуг',
          subtitle: 'Управление публикацией и активностью услуг',
        ),
        const SizedBox(height: 16),
        if (_pendingServices.isNotEmpty) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ожидают модерации: ${_pendingServices.length}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._pendingServices.map(
                    (service) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppPalette.mist,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service.name,
                              style: Theme.of(context).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${service.categoryName} • ${service.partnerName}',
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => _reviewService(
                                      service,
                                      approved: false,
                                    ),
                                    child: const Text('Отклонить'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        _reviewService(service, approved: true),
                                    child: const Text('Одобрить'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        ..._services.map(
          (service) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('${service.categoryName} • ${service.partnerName}'),
                    const SizedBox(height: 8),
                    Text(
                      '${formatPrice(service.priceFrom)} - ${formatPrice(service.priceTo)}',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              await widget.scope.adminServicesUseCases
                                  .setActiveStatus(service.id, false);
                              if (!mounted) {
                                return;
                              }
                              await _load();
                            },
                            child: const Text('Деактивировать'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await widget.scope.adminServicesUseCases
                                  .setActiveStatus(service.id, true);
                              if (!mounted) {
                                return;
                              }
                              await _load();
                            },
                            child: const Text('Активировать'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoriesTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        SectionTitle(
          title: 'Категории',
          subtitle: 'Управление категориями каталога',
          action: ElevatedButton.icon(
            onPressed: _showCategoryEditor,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Новая'),
          ),
        ),
        const SizedBox(height: 16),
        ..._categories.map(
          (category) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: ListTile(
                title: Text(category.displayName),
                subtitle: Text(category.slug),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) async {
                    if (value == 'edit') {
                      await _showCategoryEditor(category);
                    } else {
                      await widget.scope.adminCategoriesUseCases.deleteCategory(
                        category.id,
                      );
                      if (!mounted) {
                        return;
                      }
                      await _load();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Редактировать')),
                    PopupMenuItem(value: 'delete', child: Text('Удалить')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlansTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        SectionTitle(
          title: 'Тарифные планы',
          subtitle: 'Управление доступными тарифами для партнеров',
          action: ElevatedButton.icon(
            onPressed: _showPlanEditor,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Новый тариф'),
          ),
        ),
        const SizedBox(height: 16),
        ..._plans.map(
          (plan) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(plan.description),
                    const SizedBox(height: 8),
                    Text(
                      plan.isFree
                          ? 'Бесплатно'
                          : '${formatPrice(plan.price)} • ${plan.durationDays} дней',
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _showPlanEditor(plan),
                            child: const Text('Редактировать'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              if (plan.status.toUpperCase() == 'ACTIVE') {
                                await widget
                                    .scope
                                    .adminSubscriptionPlansUseCases
                                    .deactivatePlan(plan.id);
                              } else {
                                await widget
                                    .scope
                                    .adminSubscriptionPlansUseCases
                                    .activatePlan(plan.id);
                              }
                              if (!mounted) {
                                return;
                              }
                              await _load();
                            },
                            child: Text(
                              plan.status.toUpperCase() == 'ACTIVE'
                                  ? 'Деактивировать'
                                  : 'Активировать',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        const SectionTitle(
          title: 'Модерация отзывов',
          subtitle: 'Скрывайте или удаляйте отзывы при нарушениях',
        ),
        const SizedBox(height: 16),
        ..._reviews.map(
          (review) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.serviceName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('${review.userFullName} • ★ ${review.rating}'),
                    const SizedBox(height: 8),
                    Text(
                      review.comment.isNotEmpty
                          ? review.comment
                          : 'Без комментария',
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              if (review.isVisible) {
                                await widget.scope.adminReviewsUseCases
                                    .hideReview(review.id);
                              } else {
                                await widget.scope.adminReviewsUseCases
                                    .showReview(review.id);
                              }
                              if (!mounted) {
                                return;
                              }
                              await _load();
                            },
                            child: Text(
                              review.isVisible ? 'Скрыть' : 'Показать',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await widget.scope.adminReviewsUseCases
                                  .deleteReview(review.id);
                              if (!mounted) {
                                return;
                              }
                              await _load();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppPalette.danger,
                            ),
                            child: const Text('Удалить'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStoriesTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        const SectionTitle(
          title: 'Модерация stories',
          subtitle: 'Контроль публикаций партнеров',
        ),
        const SizedBox(height: 16),
        ..._stories.map(
          (story) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: ListTile(
                title: Text(story.serviceName),
                subtitle: Text('${story.partnerCompanyName} • ${story.status}'),
                trailing: ElevatedButton(
                  onPressed: () async {
                    await widget.scope.adminStoriesUseCases.removeStory(
                      story.id,
                    );
                    if (!mounted) {
                      return;
                    }
                    await _load();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppPalette.danger,
                  ),
                  child: const Text('Снять'),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bodies = [
      _buildUsersTab(),
      _buildPartnersTab(),
      _buildServicesTab(),
      _buildCategoriesTab(),
      _buildPlansTab(),
      _buildReviewsTab(),
      _buildStoriesTab(),
    ];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Пользователи')),
                ButtonSegment(value: 1, label: Text('Заявки')),
                ButtonSegment(value: 2, label: Text('Услуги')),
                ButtonSegment(value: 3, label: Text('Категории')),
                ButtonSegment(value: 4, label: Text('Тарифы')),
                ButtonSegment(value: 5, label: Text('Отзывы')),
                ButtonSegment(value: 6, label: Text('Stories')),
              ],
              selected: {_tabIndex},
              onSelectionChanged: (selection) {
                setState(() => _tabIndex = selection.first);
              },
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(onRefresh: _load, child: bodies[_tabIndex]),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppPalette.mist,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$label: $value',
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
