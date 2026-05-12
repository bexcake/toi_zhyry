import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

class PartnerDashboardPage extends StatefulWidget {
  const PartnerDashboardPage({
    super.key,
    required this.scope,
    required this.refreshToken,
  });

  final AppScope scope;
  final int refreshToken;

  @override
  State<PartnerDashboardPage> createState() => _PartnerDashboardPageState();
}

class _PartnerDashboardPageState extends State<PartnerDashboardPage> {
  int _tabIndex = 0;
  bool _loading = true;
  List<ServiceItem> _services = const [];
  List<BookingItem> _bookings = const [];
  List<StoryItem> _stories = const [];
  List<SubscriptionPlan> _plans = const [];
  List<PartnerSubscription> _history = const [];
  List<ReviewItem> _reviews = const [];
  ReviewSummary? _reviewSummary;
  PartnerSubscription? _activeSubscription;
  String? _selectedServiceId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant PartnerDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final servicesPage = await widget.scope.partnerServicesUseCases
          .getMyServices(size: 50);
      final bookingsPage = await widget.scope.partnerBookingsUseCases
          .getBookings(size: 50);
      final storiesPage = await widget.scope.partnerStoriesUseCases
          .getMyStories(size: 50);
      final plans = await widget.scope.subscriptionUseCases.getAvailablePlans();
      final historyPage = await widget.scope.subscriptionUseCases
          .getSubscriptionHistory(size: 50);

      final services = servicesPage.items;
      final selectedServiceId = _resolveSelectedServiceId(services);

      PartnerSubscription? activeSubscription;
      List<ReviewItem> reviews = const [];
      ReviewSummary? reviewSummary;

      if (selectedServiceId != null) {
        activeSubscription = await widget.scope.subscriptionUseCases
            .getActiveSubscription(selectedServiceId);
        final reviewsPage = await widget.scope.partnerReviewsUseCases
            .getServiceReviews(selectedServiceId, size: 20);
        reviews = reviewsPage.items;
        reviewSummary = await widget.scope.partnerReviewsUseCases
            .getServiceSummary(selectedServiceId);
      }

      if (!mounted) {
        return;
      }

      setState(() {
        _services = services;
        _bookings = bookingsPage.items;
        _stories = storiesPage.items;
        _plans = plans;
        _history = historyPage.items;
        _selectedServiceId = selectedServiceId;
        _activeSubscription = activeSubscription;
        _reviews = reviews;
        _reviewSummary = reviewSummary;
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

  String? _resolveSelectedServiceId(List<ServiceItem> services) {
    if (_selectedServiceId != null &&
        services.any((service) => service.id == _selectedServiceId)) {
      return _selectedServiceId;
    }
    return services.isNotEmpty ? services.first.id : null;
  }

  ServiceItem? get _selectedService {
    final id = _selectedServiceId;
    if (id == null) {
      return null;
    }
    for (final service in _services) {
      if (service.id == id) {
        return service;
      }
    }
    return null;
  }

  Future<void> _pickService(String? serviceId) async {
    setState(() => _selectedServiceId = serviceId);
    if (serviceId == null) {
      return;
    }
    try {
      final activeSubscription = await widget.scope.subscriptionUseCases
          .getActiveSubscription(serviceId);
      final reviewsPage = await widget.scope.partnerReviewsUseCases
          .getServiceReviews(serviceId, size: 20);
      final reviewSummary = await widget.scope.partnerReviewsUseCases
          .getServiceSummary(serviceId);
      if (!mounted) {
        return;
      }
      setState(() {
        _activeSubscription = activeSubscription;
        _reviews = reviewsPage.items;
        _reviewSummary = reviewSummary;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _showServiceEditor([ServiceItem? service]) async {
    final categories = await widget.scope.partnerServicesUseCases
        .getCategories();
    if (!mounted) {
      return;
    }
    final categoryId = ValueNotifier<String?>(
      service?.categoryId ??
          (categories.isNotEmpty ? categories.first.id : null),
    );
    final nameController = TextEditingController(text: service?.name ?? '');
    final shortController = TextEditingController(
      text: service?.shortDescription ?? '',
    );
    final fullController = TextEditingController(
      text: service?.fullDescription ?? '',
    );
    final priceFromController = TextEditingController(
      text: service == null ? '' : service.priceFrom.toString(),
    );
    final priceToController = TextEditingController(
      text: service == null ? '' : service.priceTo.toString(),
    );
    final priceTypeController = TextEditingController(
      text: service?.priceType ?? 'FIXED',
    );
    final cityController = TextEditingController(text: service?.city ?? '');
    final addressController = TextEditingController(
      text: service?.address ?? '',
    );
    final thumbnailController = TextEditingController(
      text: service?.thumbnail ?? '',
    );
    final imagesController = TextEditingController(
      text: service?.images.join(', ') ?? '',
    );
    bool saving = false;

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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      service == null
                          ? 'Новая услуга'
                          : 'Редактирование услуги',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ValueListenableBuilder<String?>(
                      valueListenable: categoryId,
                      builder: (_, value, __) {
                        return DropdownButtonFormField<String>(
                          value: value,
                          items: categories
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item.id,
                                  child: Text(item.displayName),
                                ),
                              )
                              .toList(),
                          onChanged: (next) => categoryId.value = next,
                          decoration: const InputDecoration(
                            labelText: 'Категория',
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Название'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: shortController,
                      decoration: const InputDecoration(
                        labelText: 'Краткое описание',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: fullController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Полное описание',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceFromController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Цена от'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceToController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Цена до'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceTypeController,
                      decoration: const InputDecoration(labelText: 'Тип цены'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cityController,
                      decoration: const InputDecoration(labelText: 'Город'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: addressController,
                      decoration: const InputDecoration(labelText: 'Адрес'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: thumbnailController,
                      decoration: const InputDecoration(
                        labelText: 'URL обложки',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: imagesController,
                      decoration: const InputDecoration(
                        labelText: 'URL изображений через запятую',
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: saving
                            ? null
                            : () async {
                                final selectedCategoryId = categoryId.value;
                                if (selectedCategoryId == null) {
                                  return;
                                }
                                setSheetState(() => saving = true);
                                try {
                                  final images = imagesController.text
                                      .split(',')
                                      .map((item) => item.trim())
                                      .where((item) => item.isNotEmpty)
                                      .toList();
                                  if (service == null) {
                                    await widget.scope.partnerServicesUseCases
                                        .createService(
                                          categoryId: selectedCategoryId,
                                          name: nameController.text,
                                          shortDescription:
                                              shortController.text,
                                          fullDescription: fullController.text,
                                          priceFrom:
                                              double.tryParse(
                                                priceFromController.text,
                                              ) ??
                                              0,
                                          priceTo:
                                              double.tryParse(
                                                priceToController.text,
                                              ) ??
                                              0,
                                          priceType: priceTypeController.text,
                                          city: cityController.text,
                                          address: addressController.text,
                                          thumbnail: thumbnailController.text
                                              .trim(),
                                          imageUrls: images,
                                        );
                                  } else {
                                    await widget.scope.partnerServicesUseCases
                                        .updateService(
                                          serviceId: service.id,
                                          name: nameController.text,
                                          shortDescription:
                                              shortController.text,
                                          fullDescription: fullController.text,
                                          priceFrom:
                                              double.tryParse(
                                                priceFromController.text,
                                              ) ??
                                              0,
                                          priceTo:
                                              double.tryParse(
                                                priceToController.text,
                                              ) ??
                                              0,
                                          priceType: priceTypeController.text,
                                          city: cityController.text,
                                          address: addressController.text,
                                          thumbnail: thumbnailController.text
                                              .trim(),
                                          imageUrls: images,
                                        );
                                  }
                                  if (!mounted || !sheetContext.mounted) {
                                    return;
                                  }
                                  Navigator.of(sheetContext).pop();
                                  await _load();
                                } catch (error) {
                                  if (!mounted) {
                                    return;
                                  }
                                  ScaffoldMessenger.of(
                                    this.context,
                                  ).showSnackBar(
                                    SnackBar(content: Text('$error')),
                                  );
                                } finally {
                                  if (mounted) {
                                    setSheetState(() => saving = false);
                                  }
                                }
                              },
                        child: Text(saving ? 'Сохраняем...' : 'Сохранить'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _deleteService(ServiceItem service) async {
    try {
      final message = await widget.scope.partnerServicesUseCases.deleteService(
        service.id,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      await _load();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _subscribe(ServiceItem service, SubscriptionPlan plan) async {
    try {
      final created = await widget.scope.subscriptionUseCases
          .subscribeServiceToPlan(serviceId: service.id, planId: plan.id);
      if (!mounted) {
        return;
      }
      if (created.isPending) {
        await _paySubscription(created);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Подписка активирована')));
      }
      await _load();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _paySubscription(PartnerSubscription subscription) async {
    String method = 'KASPI';
    bool processing = false;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Оплата подписки',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${subscription.serviceName} • ${subscription.plan.name}',
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: method,
                    items: const [
                      DropdownMenuItem(value: 'KASPI', child: Text('Kaspi')),
                      DropdownMenuItem(
                        value: 'BANK_CARD',
                        child: Text('Банковская карта'),
                      ),
                      DropdownMenuItem(
                        value: 'GOOGLE_PAY',
                        child: Text('Google Pay'),
                      ),
                      DropdownMenuItem(
                        value: 'APPLE_PAY',
                        child: Text('Apple Pay'),
                      ),
                    ],
                    onChanged: (value) => method = value ?? method,
                    decoration: const InputDecoration(
                      labelText: 'Способ оплаты',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: processing
                          ? null
                          : () async {
                              setSheetState(() => processing = true);
                              try {
                                final result = await widget
                                    .scope
                                    .paymentUseCases
                                    .processSubscriptionPayment(
                                      subscriptionId: subscription.id,
                                      paymentMethod: method,
                                    );
                                if (!mounted || !sheetContext.mounted) {
                                  return;
                                }
                                Navigator.of(sheetContext).pop();
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(content: Text(result.message)),
                                );
                                await _load();
                              } catch (error) {
                                if (!mounted) {
                                  return;
                                }
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(content: Text('$error')),
                                );
                              } finally {
                                if (mounted) {
                                  setSheetState(() => processing = false);
                                }
                              }
                            },
                      child: Text(processing ? 'Оплачиваем...' : 'Оплатить'),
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

  Future<void> _cancelPendingSubscription(
    PartnerSubscription subscription,
  ) async {
    try {
      await widget.scope.subscriptionUseCases.cancelSubscription(
        subscription.id,
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Подписка отменена')));
      await _load();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _showStoryCreator() async {
    final service = _selectedService;
    if (service == null) {
      return;
    }
    final mediaUrlController = TextEditingController();
    final captionController = TextEditingController();
    String mediaType = 'IMAGE';
    String paymentMethod = 'KASPI';
    bool publishing = false;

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
                children: [
                  Text(
                    'Новая сторис',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(service.name),
                  const SizedBox(height: 12),
                  TextField(
                    controller: mediaUrlController,
                    decoration: const InputDecoration(labelText: 'Media URL'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: captionController,
                    decoration: const InputDecoration(labelText: 'Подпись'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: mediaType,
                    items: const [
                      DropdownMenuItem(
                        value: 'IMAGE',
                        child: Text('Изображение'),
                      ),
                      DropdownMenuItem(value: 'VIDEO', child: Text('Видео')),
                    ],
                    onChanged: (value) => mediaType = value ?? mediaType,
                    decoration: const InputDecoration(labelText: 'Тип media'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: paymentMethod,
                    items: const [
                      DropdownMenuItem(value: 'KASPI', child: Text('Kaspi')),
                      DropdownMenuItem(
                        value: 'BANK_CARD',
                        child: Text('Банковская карта'),
                      ),
                      DropdownMenuItem(
                        value: 'GOOGLE_PAY',
                        child: Text('Google Pay'),
                      ),
                      DropdownMenuItem(
                        value: 'APPLE_PAY',
                        child: Text('Apple Pay'),
                      ),
                    ],
                    onChanged: (value) =>
                        paymentMethod = value ?? paymentMethod,
                    decoration: const InputDecoration(
                      labelText: 'Оплата продвижения',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: publishing
                          ? null
                          : () async {
                              setSheetState(() => publishing = true);
                              try {
                                await widget.scope.partnerStoriesUseCases
                                    .createStory(
                                      serviceId: service.id,
                                      mediaUrl: mediaUrlController.text,
                                      mediaType: mediaType,
                                      caption: captionController.text,
                                      paymentMethod: paymentMethod,
                                    );
                                if (!mounted || !sheetContext.mounted) {
                                  return;
                                }
                                Navigator.of(sheetContext).pop();
                                await _load();
                              } catch (error) {
                                if (!mounted) {
                                  return;
                                }
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(content: Text('$error')),
                                );
                              } finally {
                                if (mounted) {
                                  setSheetState(() => publishing = false);
                                }
                              }
                            },
                      child: Text(publishing ? 'Публикуем...' : 'Опубликовать'),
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

  Future<void> _handleBookingAction(BookingItem booking, String action) async {
    try {
      if (action == 'confirm') {
        await widget.scope.partnerBookingsUseCases.confirmBooking(booking.id);
      } else if (action == 'complete') {
        await widget.scope.partnerBookingsUseCases.completeBooking(booking.id);
      } else {
        await widget.scope.partnerBookingsUseCases.rejectBooking(booking.id);
      }
      if (!mounted) {
        return;
      }
      await _load();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Widget _buildServicesTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        SectionTitle(
          title: 'Мои услуги',
          subtitle: 'Публикация и управление карточками услуг партнера',
          action: ElevatedButton.icon(
            onPressed: _showServiceEditor,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Добавить'),
          ),
        ),
        const SizedBox(height: 16),
        if (_services.isEmpty)
          const EmptyStateCard(
            icon: Icons.storefront_outlined,
            title: 'Услуг пока нет',
            message:
                'Создайте первую услугу, чтобы открыть бронирования и подписки.',
          )
        else
          ..._services.map(
            (service) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        service.shortDescription.isNotEmpty
                            ? service.shortDescription
                            : service.fullDescription,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          MetaBadge(
                            icon: Icons.sell_outlined,
                            label: formatServicePrice(service),
                          ),
                          MetaBadge(
                            icon: Icons.location_on_outlined,
                            label: service.city,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _showServiceEditor(service),
                              child: const Text('Редактировать'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _deleteService(service),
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

  Widget _buildSubscriptionsTab() {
    final service = _selectedService;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        const SectionTitle(
          title: 'Подписки',
          subtitle:
              'Подключайте тарифы для отдельных услуг и продлевайте публикации',
        ),
        const SizedBox(height: 16),
        if (_services.isEmpty)
          const EmptyStateCard(
            icon: Icons.workspace_premium_outlined,
            title: 'Нет услуг для подписки',
            message:
                'Сначала создайте услугу, затем выберите для нее тарифный план.',
          )
        else ...[
          DropdownButtonFormField<String>(
            value: _selectedServiceId,
            items: _services
                .map(
                  (item) =>
                      DropdownMenuItem(value: item.id, child: Text(item.name)),
                )
                .toList(),
            onChanged: _pickService,
            decoration: const InputDecoration(labelText: 'Услуга'),
          ),
          const SizedBox(height: 16),
          if (_activeSubscription != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Текущая подписка',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(_activeSubscription!.plan.name),
                    const SizedBox(height: 6),
                    Text(
                      'До ${formatDateTimeLabel(_activeSubscription!.expiresAt)}',
                    ),
                  ],
                ),
              ),
            )
          else
            const EmptyStateCard(
              icon: Icons.workspace_premium_outlined,
              title: 'Активной подписки нет',
              message:
                  'Выберите тариф ниже, чтобы активировать публикацию услуги.',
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
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(plan.description),
                      const SizedBox(height: 10),
                      Text(
                        plan.isFree
                            ? 'Бесплатно'
                            : '${formatPrice(plan.price)} • ${plan.durationDays} дней',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppPalette.teal,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: service == null
                              ? null
                              : () => _subscribe(service, plan),
                          child: const Text('Подключить'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const SectionTitle(title: 'История подписок'),
          const SizedBox(height: 12),
          if (_history.isEmpty)
            const EmptyStateCard(
              icon: Icons.history_rounded,
              title: 'История пока пуста',
              message: 'Оформленные подписки появятся здесь.',
            )
          else
            ..._history.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: ListTile(
                    title: Text(item.serviceName),
                    subtitle: Text('${item.plan.name} • ${item.status}'),
                    trailing: item.isPending
                        ? PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'pay') {
                                _paySubscription(item);
                              } else {
                                _cancelPendingSubscription(item);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'pay',
                                child: Text('Оплатить'),
                              ),
                              PopupMenuItem(
                                value: 'cancel',
                                child: Text('Отменить'),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildBookingsTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        const SectionTitle(
          title: 'Бронирования',
          subtitle:
              'Входящие заявки клиентов и подтверждение выполненных услуг',
        ),
        const SizedBox(height: 16),
        if (_bookings.isEmpty)
          const EmptyStateCard(
            icon: Icons.event_busy_outlined,
            title: 'Бронирований пока нет',
            message:
                'Когда клиенты начнут оформлять заявки, они появятся здесь.',
          )
        else
          ..._bookings.map(
            (booking) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.serviceName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${booking.partnerCompanyName} • ${booking.eventDate} ${booking.eventTime}',
                      ),
                      const SizedBox(height: 8),
                      MetaBadge(
                        icon: Icons.info_outline_rounded,
                        label: statusLabel(booking.status),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          if (booking.status.toUpperCase() ==
                              'PENDING_CONFIRMATION') ...[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    _handleBookingAction(booking, 'reject'),
                                child: const Text('Отклонить'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () =>
                                    _handleBookingAction(booking, 'confirm'),
                                child: const Text('Подтвердить'),
                              ),
                            ),
                          ] else if (booking.status.toUpperCase() ==
                              'CONFIRMED')
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () =>
                                    _handleBookingAction(booking, 'complete'),
                                child: const Text('Завершить'),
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
          title: 'Отзывы',
          subtitle: 'Оценки клиентов по вашим услугам',
        ),
        const SizedBox(height: 16),
        if (_services.isEmpty)
          const EmptyStateCard(
            icon: Icons.rate_review_outlined,
            title: 'Нет услуг для аналитики',
            message: 'После публикации услуг здесь появятся отзывы и рейтинг.',
          )
        else ...[
          DropdownButtonFormField<String>(
            value: _selectedServiceId,
            items: _services
                .map(
                  (item) =>
                      DropdownMenuItem(value: item.id, child: Text(item.name)),
                )
                .toList(),
            onChanged: _pickService,
            decoration: const InputDecoration(labelText: 'Услуга'),
          ),
          const SizedBox(height: 16),
          if (_reviewSummary != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        title: 'Средняя оценка',
                        value: _reviewSummary!.averageRating.toStringAsFixed(1),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        title: 'Отзывов',
                        value: '${_reviewSummary!.totalReviews}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          if (_reviews.isEmpty)
            const EmptyStateCard(
              icon: Icons.reviews_outlined,
              title: 'Отзывов пока нет',
              message: 'Первые оценки клиентов появятся здесь.',
            )
          else
            ..._reviews.map(
              (review) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: ListTile(
                    title: Text(review.userFullName),
                    subtitle: Text(
                      review.comment.isNotEmpty
                          ? review.comment
                          : 'Без комментария',
                    ),
                    trailing: Text('★ ${review.rating}'),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildStoriesTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
      children: [
        SectionTitle(
          title: 'Сторис',
          subtitle: 'Продвигайте услуги через короткие публикации',
          action: ElevatedButton.icon(
            onPressed: _selectedService == null ? null : _showStoryCreator,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('Новая'),
          ),
        ),
        const SizedBox(height: 16),
        if (_services.isNotEmpty)
          DropdownButtonFormField<String>(
            value: _selectedServiceId,
            items: _services
                .map(
                  (item) =>
                      DropdownMenuItem(value: item.id, child: Text(item.name)),
                )
                .toList(),
            onChanged: _pickService,
            decoration: const InputDecoration(labelText: 'Услуга'),
          ),
        const SizedBox(height: 16),
        if (_stories.isEmpty)
          const EmptyStateCard(
            icon: Icons.auto_stories_outlined,
            title: 'Сторис пока нет',
            message:
                'Опубликуйте первую сторис, чтобы привлечь внимание к услуге.',
          )
        else
          ..._stories.map(
            (story) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        story.serviceName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        story.caption.isNotEmpty
                            ? story.caption
                            : story.mediaUrl,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          MetaBadge(
                            icon: Icons.visibility_outlined,
                            label: '${story.viewsCount}',
                          ),
                          MetaBadge(
                            icon: Icons.info_outline_rounded,
                            label: story.status,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            await widget.scope.partnerStoriesUseCases
                                .deleteStory(story.id);
                            if (!mounted) {
                              return;
                            }
                            await _load();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppPalette.danger,
                          ),
                          child: const Text('Удалить сторис'),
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

  @override
  Widget build(BuildContext context) {
    final bodies = [
      _buildServicesTab(),
      _buildSubscriptionsTab(),
      _buildBookingsTab(),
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
                ButtonSegment(value: 0, label: Text('Услуги')),
                ButtonSegment(value: 1, label: Text('Подписки')),
                ButtonSegment(value: 2, label: Text('Брони')),
                ButtonSegment(value: 3, label: Text('Отзывы')),
                ButtonSegment(value: 4, label: Text('Сторис')),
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppPalette.mist,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.black54),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
