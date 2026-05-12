import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({
    super.key,
    required this.scope,
    required this.refreshToken,
    required this.onOpenService,
  });

  final AppScope scope;
  final int refreshToken;
  final ValueChanged<String> onOpenService;

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  bool _loading = true;
  List<ServiceItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant FavoritesPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await widget.scope.favoritesUseCases.getFavorites();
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

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: [
          const SectionTitle(
            title: 'Избранное',
            subtitle: 'Услуги, к которым вы хотите вернуться',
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
              icon: Icons.favorite_border_rounded,
              title: 'Пока пусто',
              message:
                  'Добавляйте понравившиеся услуги в избранное из карточки сервиса.',
            )
          else
            ..._items.map(
              (service) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: ServiceCard(
                  service: service,
                  onTap: () => widget.onOpenService(service.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
