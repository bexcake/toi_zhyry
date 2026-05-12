import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.scope,
    required this.refreshToken,
    required this.onOpenService,
    required this.onOpenCatalog,
  });

  final AppScope scope;
  final int refreshToken;
  final ValueChanged<String> onOpenService;
  final void Function(String? searchQuery, String? categoryLabel) onOpenCatalog;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  bool _loading = true;
  List<ServiceCategory> _categories = const [];
  List<ServiceItem> _services = const [];
  List<ReviewItem> _reviews = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _load();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final categories = await widget.scope.catalogUseCases.getCategories();
      final services = await widget.scope.catalogUseCases.getPopularServices();
      final reviews = <ReviewItem>[];
      for (final service in services.take(3)) {
        final items = await widget.scope.reviewsUseCases.getServiceReviews(
          service.id,
          size: 1,
        );
        if (items.isNotEmpty) {
          reviews.add(items.first);
        }
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _categories = categories.take(5).toList();
        _services = services;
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

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF165383), Color(0xFF00AFAE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Организуйте незабываемое событие',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Рестораны, ведущие, декор, фото и другие партнеры в одном мобильном приложении.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Найдите услугу или категорию',
                    suffixIcon: IconButton(
                      onPressed: () => widget.onOpenCatalog(
                        _searchController.text.trim().isEmpty
                            ? null
                            : _searchController.text.trim(),
                        null,
                      ),
                      icon: const Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories
                      .map(
                        (category) => InkWell(
                          onTap: () =>
                              widget.onOpenCatalog(null, category.displayName),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Text(
                              category.displayName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionTitle(
            title: 'Популярные категории',
            subtitle: 'Быстрый переход к самым востребованным услугам',
          ),
          const SizedBox(height: 14),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else
            SizedBox(
              height: 136,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final category = _categories[index];
                  return InkWell(
                    onTap: () =>
                        widget.onOpenCatalog(null, category.displayName),
                    borderRadius: BorderRadius.circular(24),
                    child: Container(
                      width: 160,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CircleAvatar(
                            radius: 22,
                            backgroundColor: Color(0x1F00AFAE),
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              color: Color(0xFF00AFAE),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomLeft,
                              child: Text(
                                category.displayName,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 28),
          SectionTitle(
            title: 'Популярные услуги',
            action: TextButton(
              onPressed: () => widget.onOpenCatalog(null, null),
              child: const Text('Смотреть все'),
            ),
          ),
          const SizedBox(height: 14),
          if (_services.isEmpty && !_loading)
            const EmptyStateCard(
              icon: Icons.storefront_outlined,
              title: 'Услуги пока не найдены',
              message:
                  'Список услуг обновится автоматически, как только в каталоге появятся доступные предложения.',
            )
          else
            ..._services.map(
              (service) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ServiceCard(
                  service: service,
                  onTap: () => widget.onOpenService(service.id),
                ),
              ),
            ),
          const SizedBox(height: 28),
          const SectionTitle(
            title: 'Отзывы клиентов',
            subtitle: 'Реальные впечатления о прошедших мероприятиях',
          ),
          const SizedBox(height: 14),
          if (_reviews.isEmpty)
            const EmptyStateCard(
              icon: Icons.reviews_outlined,
              title: 'Отзывов пока нет',
              message:
                  'Как только клиенты начнут оставлять оценки, они появятся здесь.',
            )
          else
            ..._reviews.map(
              (review) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: const Color(0xFFFFD166),
                              child: Text(
                                review.userFullName.isNotEmpty
                                    ? review.userFullName[0].toUpperCase()
                                    : 'U',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    review.userFullName.isNotEmpty
                                        ? review.userFullName
                                        : 'Пользователь',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  Text(
                                    review.serviceName,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),
                            Text('★ ${review.rating}'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          review.comment.isNotEmpty
                              ? review.comment
                              : 'Без комментария',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(height: 1.45),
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
