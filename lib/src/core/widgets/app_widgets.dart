import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/app_entities.dart';
import '../theme/app_theme.dart';

final NumberFormat _priceFormat = NumberFormat.decimalPattern('ru_RU');
final DateFormat _shortDateFormat = DateFormat('d MMMM', 'ru_RU');
final DateFormat _dateTimeFormat = DateFormat('d MMM yyyy, HH:mm', 'ru_RU');

String formatPrice(double value) => '${_priceFormat.format(value.round())} тг';

String formatServicePrice(ServiceItem service) {
  if (service.priceFrom > 0 && service.priceTo > service.priceFrom) {
    return '${formatPrice(service.priceFrom)} - ${formatPrice(service.priceTo)}';
  }
  if (service.priceFrom > 0) {
    return formatPrice(service.priceFrom);
  }
  if (service.priceTo > 0) {
    return formatPrice(service.priceTo);
  }
  return 'Цена уточняется';
}

String formatSimpleDate(DateTime? value) =>
    value == null ? 'Не указано' : _shortDateFormat.format(value);

String formatDateTimeLabel(DateTime? value) =>
    value == null ? 'Недавно' : _dateTimeFormat.format(value);

String statusLabel(String status) {
  switch (status.toUpperCase()) {
    case 'PENDING_CONFIRMATION':
      return 'Ожидает подтверждения';
    case 'CONFIRMED':
      return 'Подтверждено';
    case 'REJECTED':
      return 'Отклонено';
    case 'COMPLETED':
      return 'Завершено';
    case 'CANCELLED':
      return 'Отменено';
    case 'EXPIRED':
      return 'Истекло';
    default:
      return status;
  }
}

Color statusColor(String status) {
  switch (status.toUpperCase()) {
    case 'CONFIRMED':
      return const Color(0xFF1FA971);
    case 'COMPLETED':
      return AppPalette.teal;
    case 'CANCELLED':
    case 'REJECTED':
      return AppPalette.danger;
    case 'PENDING_CONFIRMATION':
      return AppPalette.gold;
    default:
      return AppPalette.navy;
  }
}

class AppGradientBackground extends StatelessWidget {
  const AppGradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF6FBFF), Color(0xFFF3F7FA)],
            ),
          ),
        ),
        Positioned(
          top: -80,
          right: -40,
          child: _GlowCircle(
            size: 180,
            color: AppPalette.teal.withValues(alpha: 0.12),
          ),
        ),
        Positioned(
          top: 120,
          left: -30,
          child: _GlowCircle(
            size: 120,
            color: AppPalette.gold.withValues(alpha: 0.18),
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.showSubtitle = false});

  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppPalette.navy, AppPalette.teal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          child: const Text(
            'TZ',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Toi Zhyry',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            if (showSubtitle)
              Text(
                'Сервис для организации важных событий',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.black54),
              ),
          ],
        ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                ),
              ],
            ],
          ),
        ),
        if (action != null) action!,
      ],
    );
  }
}

class ServiceCard extends StatelessWidget {
  const ServiceCard({super.key, required this.service, required this.onTap});

  final ServiceItem service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 1.25,
                  child: NetworkImageBox(
                    imageUrl: service.primaryImage,
                    placeholderLabel: service.categoryName,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      service.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (service.isFavorite)
                    const Icon(
                      Icons.favorite_rounded,
                      color: AppPalette.teal,
                      size: 20,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                service.shortDescription.isNotEmpty
                    ? service.shortDescription
                    : service.fullDescription,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  MetaBadge(
                    icon: Icons.location_on_outlined,
                    label: service.city,
                  ),
                  MetaBadge(
                    icon: Icons.star_rounded,
                    label: service.rating.toStringAsFixed(1),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                formatServicePrice(service),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppPalette.teal,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MetaBadge extends StatelessWidget {
  const MetaBadge({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppPalette.mist,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppPalette.navy),
          const SizedBox(width: 6),
          Text(
            label.isNotEmpty ? label : 'Не указано',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class NetworkImageBox extends StatelessWidget {
  const NetworkImageBox({
    super.key,
    required this.imageUrl,
    required this.placeholderLabel,
  });

  final String imageUrl;
  final String placeholderLabel;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _PlaceholderImage(label: placeholderLabel);
    }
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _PlaceholderImage(label: placeholderLabel),
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }
        return const ColoredBox(
          color: Colors.white,
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  const _PlaceholderImage({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      alignment: Alignment.bottomLeft,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppPalette.navy, AppPalette.teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Text(
        label.isNotEmpty ? label : 'Toi Zhyry',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppPalette.teal.withValues(alpha: 0.12),
              child: Icon(icon, color: AppPalette.teal, size: 28),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.black54),
            ),
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}
