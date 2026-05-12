import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';
import '../../chats/presentation/chats_page.dart';

class ServiceDetailPage extends StatefulWidget {
  const ServiceDetailPage({
    super.key,
    required this.scope,
    required this.serviceId,
  });

  final AppScope scope;
  final String serviceId;

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
  bool _loading = true;
  ServiceItem? _service;
  ReviewSummary? _summary;
  List<ReviewItem> _reviews = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final service = await widget.scope.catalogUseCases.getServiceDetail(
        widget.serviceId,
      );
      final summary = await widget.scope.reviewsUseCases.getServiceSummary(
        widget.serviceId,
      );
      final reviews = await widget.scope.reviewsUseCases.getServiceReviews(
        widget.serviceId,
        size: 8,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _service = service;
        _summary = summary;
        _reviews = reviews;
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

  Future<void> _toggleFavorite() async {
    final service = _service;
    if (service == null) {
      return;
    }
    try {
      if (service.isFavorite) {
        await widget.scope.favoritesUseCases.remove(service.id);
      } else {
        await widget.scope.favoritesUseCases.add(service.id);
      }
      if (!mounted) {
        return;
      }
      setState(
        () => _service = service.copyWith(isFavorite: !service.isFavorite),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            service.isFavorite
                ? 'Удалено из избранного'
                : 'Добавлено в избранное',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  Future<void> _showOrderSheet({required bool addToCart}) async {
    final service = _service;
    if (service == null) {
      return;
    }

    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 18, minute: 0);
    final guestsController = TextEditingController(text: '80');
    final notesController = TextEditingController();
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionTitle(
                    title: addToCart
                        ? 'Добавить в корзину'
                        : 'Забронировать услугу',
                    subtitle:
                        'Укажите детали мероприятия, чтобы продолжить оформление.',
                  ),
                  const SizedBox(height: 18),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Дата мероприятия'),
                    subtitle: Text(formatSimpleDate(selectedDate)),
                    trailing: const Icon(Icons.calendar_today_rounded),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        initialDate: selectedDate,
                      );
                      if (picked != null) {
                        setSheetState(() => selectedDate = picked);
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Время'),
                    subtitle: Text(selectedTime.format(context)),
                    trailing: const Icon(Icons.schedule_rounded),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: selectedTime,
                      );
                      if (picked != null) {
                        setSheetState(() => selectedTime = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: guestsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Количество гостей',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Комментарий'),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                              setSheetState(() => saving = true);
                              final hh = selectedTime.hour.toString().padLeft(
                                2,
                                '0',
                              );
                              final mm = selectedTime.minute.toString().padLeft(
                                2,
                                '0',
                              );
                              try {
                                if (addToCart) {
                                  await widget.scope.cartUseCases.add(
                                    serviceId: service.id,
                                    eventDate: selectedDate,
                                    quantity:
                                        int.tryParse(guestsController.text) ??
                                        1,
                                    notes: notesController.text,
                                  );
                                } else {
                                  await widget.scope.bookingsUseCases
                                      .createBooking(
                                        serviceId: service.id,
                                        eventDate: selectedDate,
                                        eventTime: '$hh:$mm',
                                        guestsCount:
                                            int.tryParse(
                                              guestsController.text,
                                            ) ??
                                            1,
                                        notes: notesController.text,
                                      );
                                }
                                if (!mounted || !sheetContext.mounted) {
                                  return;
                                }
                                Navigator.of(sheetContext).pop();
                                Navigator.of(this.context).pop(true);
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      addToCart
                                          ? 'Услуга добавлена в корзину'
                                          : 'Бронирование создано',
                                    ),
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
                                  setSheetState(() => saving = false);
                                }
                              }
                            },
                      child: Text(
                        saving
                            ? 'Отправляем...'
                            : addToCart
                            ? 'Добавить в корзину'
                            : 'Подтвердить',
                      ),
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

  Future<void> _openChat() async {
    final service = _service;
    if (service == null) {
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ChatsPage(scope: widget.scope, initialPartnerId: service.partnerId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = _service;
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : service == null
          ? const Center(child: Text('Не удалось загрузить услугу'))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 120),
                children: [
                  SizedBox(
                    height: 340,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        NetworkImageBox(
                          imageUrl: service.primaryImage,
                          placeholderLabel: service.categoryName,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.08),
                                Colors.black.withValues(alpha: 0.7),
                              ],
                            ),
                          ),
                        ),
                        SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    _TopActionButton(
                                      icon: Icons.arrow_back_rounded,
                                      onTap: () => Navigator.of(
                                        context,
                                      ).pop(service.isFavorite),
                                    ),
                                    const Spacer(),
                                    _TopActionButton(
                                      icon: service.isFavorite
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      onTap: _toggleFavorite,
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                Text(
                                  service.categoryName,
                                  style: Theme.of(context).textTheme.labelLarge
                                      ?.copyWith(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  service.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 8,
                                  children: [
                                    _HeroMeta(
                                      icon: Icons.location_on_rounded,
                                      label: service.city,
                                    ),
                                    _HeroMeta(
                                      icon: Icons.star_rounded,
                                      label:
                                          '${(_summary?.averageRating ?? service.rating).toStringAsFixed(1)} · ${_summary?.totalReviews ?? service.reviewsCount}',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  formatServicePrice(service),
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: AppPalette.teal,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  service.shortDescription.isNotEmpty
                                      ? service.shortDescription
                                      : service.fullDescription,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodyLarge?.copyWith(height: 1.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle(
                          title: 'Описание услуги',
                          subtitle:
                              'Контент и условия сервиса, адаптированные под мобильный экран',
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              service.fullDescription.isNotEmpty
                                  ? service.fullDescription
                                  : 'Подробное описание пока не заполнено.',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyLarge?.copyWith(height: 1.6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle(title: 'О партнере'),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: AppPalette.gold,
                                  child: Text(
                                    service.partnerName.isNotEmpty
                                        ? service.partnerName[0].toUpperCase()
                                        : 'P',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        service.partnerName,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        service.address.isNotEmpty
                                            ? service.address
                                            : service.city,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(color: Colors.black54),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const SectionTitle(title: 'Отзывы'),
                        const SizedBox(height: 12),
                        if (_reviews.isEmpty)
                          const EmptyStateCard(
                            icon: Icons.chat_bubble_outline_rounded,
                            title: 'Отзывов пока нет',
                            message:
                                'Первые оценки клиентов появятся здесь после завершенных заказов.',
                          )
                        else
                          ..._reviews.map(
                            (review) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(18),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              review.userFullName.isNotEmpty
                                                  ? review.userFullName
                                                  : 'Пользователь',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          Text('★ ${review.rating}'),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        review.comment.isNotEmpty
                                            ? review.comment
                                            : 'Без комментария',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(height: 1.5),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: service == null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _openChat,
                      icon: const Icon(Icons.forum_outlined),
                      label: const Text('Написать'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showOrderSheet(addToCart: true),
                      icon: const Icon(Icons.shopping_cart_checkout_rounded),
                      label: const Text('В корзину'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _showOrderSheet(addToCart: false),
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: const Text('Забронировать'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _TopActionButton extends StatelessWidget {
  const _TopActionButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.18),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }
}

class _HeroMeta extends StatelessWidget {
  const _HeroMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
