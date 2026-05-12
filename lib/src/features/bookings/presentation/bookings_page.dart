import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({
    super.key,
    required this.scope,
    required this.refreshToken,
  });

  final AppScope scope;
  final int refreshToken;

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  bool _loading = true;
  String? _selectedStatus;
  List<BookingItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant BookingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await widget.scope.bookingsUseCases.getBookings(
        status: _selectedStatus,
      );
      if (!mounted) {
        return;
      }
      setState(() => _items = items);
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

  Future<void> _cancelBooking(BookingItem booking) async {
    try {
      await widget.scope.bookingsUseCases.cancelBooking(booking.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Бронирование отменено')));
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

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: [
          const SectionTitle(
            title: 'Бронирования',
            subtitle: 'Ваши текущие и завершенные заявки',
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _StatusChip(
                  label: 'Все',
                  selected: _selectedStatus == null,
                  onTap: () {
                    setState(() => _selectedStatus = null);
                    _load();
                  },
                ),
                _StatusChip(
                  label: 'Ожидает',
                  selected: _selectedStatus == 'PENDING_CONFIRMATION',
                  onTap: () {
                    setState(() => _selectedStatus = 'PENDING_CONFIRMATION');
                    _load();
                  },
                ),
                _StatusChip(
                  label: 'Подтверждено',
                  selected: _selectedStatus == 'CONFIRMED',
                  onTap: () {
                    setState(() => _selectedStatus = 'CONFIRMED');
                    _load();
                  },
                ),
                _StatusChip(
                  label: 'Завершено',
                  selected: _selectedStatus == 'COMPLETED',
                  onTap: () {
                    setState(() => _selectedStatus = 'COMPLETED');
                    _load();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_items.isEmpty)
            const EmptyStateCard(
              icon: Icons.event_busy_outlined,
              title: 'Бронирований пока нет',
              message:
                  'Оформите первую заявку из карточки услуги, и она появится здесь.',
            )
          else
            ..._items.map(
              (booking) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    booking.serviceName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    booking.partnerCompanyName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor(
                                  booking.status,
                                ).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                statusLabel(booking.status),
                                style: TextStyle(
                                  color: statusColor(booking.status),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            MetaBadge(
                              icon: Icons.calendar_today_rounded,
                              label: booking.eventDate,
                            ),
                            MetaBadge(
                              icon: Icons.schedule_rounded,
                              label: booking.eventTime,
                            ),
                            MetaBadge(
                              icon: Icons.people_alt_rounded,
                              label: '${booking.guestsCount} гостей',
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          booking.notes.isNotEmpty
                              ? booking.notes
                              : 'Комментарий не добавлен',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Text(
                              formatPrice(booking.totalPrice),
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: AppPalette.teal,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const Spacer(),
                            if (booking.status == 'PENDING_CONFIRMATION' ||
                                booking.status == 'CONFIRMED')
                              TextButton.icon(
                                onPressed: () => _cancelBooking(booking),
                                icon: const Icon(Icons.close_rounded),
                                label: const Text('Отменить'),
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
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
      ),
    );
  }
}
