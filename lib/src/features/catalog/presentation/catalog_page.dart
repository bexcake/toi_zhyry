import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({
    super.key,
    required this.scope,
    required this.refreshToken,
    required this.catalogRequestKey,
    required this.initialSearch,
    required this.initialCategoryLabel,
    required this.onOpenService,
  });

  final AppScope scope;
  final int refreshToken;
  final int catalogRequestKey;
  final String? initialSearch;
  final String? initialCategoryLabel;
  final ValueChanged<String> onOpenService;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final _searchController = TextEditingController();
  bool _loading = true;
  List<ServiceCategory> _categories = const [];
  List<ServiceItem> _services = const [];
  String? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialSearch ?? '';
    _load();
  }

  @override
  void didUpdateWidget(covariant CatalogPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.catalogRequestKey != widget.catalogRequestKey ||
        oldWidget.refreshToken != widget.refreshToken) {
      _searchController.text = widget.initialSearch ?? '';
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
      final selectedId = _resolveCategoryId(
        categories,
        widget.initialCategoryLabel,
      );
      final services = await widget.scope.catalogUseCases.searchServices(
        searchQuery: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        categoryId: selectedId ?? _selectedCategoryId,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _categories = categories;
        _selectedCategoryId = selectedId ?? _selectedCategoryId;
        _services = services;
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

  String? _resolveCategoryId(List<ServiceCategory> categories, String? label) {
    if (label == null || label.isEmpty) {
      return null;
    }
    for (final category in categories) {
      if (category.displayName.toLowerCase() == label.toLowerCase()) {
        return category.id;
      }
    }
    return null;
  }

  Future<void> _reloadByFilters() async {
    setState(() => _loading = true);
    try {
      final services = await widget.scope.catalogUseCases.searchServices(
        searchQuery: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        categoryId: _selectedCategoryId,
      );
      if (!mounted) {
        return;
      }
      setState(() => _services = services);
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
      onRefresh: _reloadByFilters,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
        children: [
          const SectionTitle(
            title: 'Каталог',
            subtitle:
                'Подберите подходящие услуги по категории, городу и запросу',
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Например: ведущий, ресторан, фото',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onSubmitted: (_) => _reloadByFilters(),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _reloadByFilters,
                child: const Text('Найти'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Все'),
                    selected: _selectedCategoryId == null,
                    onSelected: (_) {
                      setState(() => _selectedCategoryId = null);
                      _reloadByFilters();
                    },
                  ),
                ),
                ..._categories.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category.displayName),
                      selected: _selectedCategoryId == category.id,
                      onSelected: (_) {
                        setState(() => _selectedCategoryId = category.id);
                        _reloadByFilters();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_services.isEmpty)
            const EmptyStateCard(
              icon: Icons.travel_explore_rounded,
              title: 'Ничего не найдено',
              message: 'Попробуйте изменить запрос или снять часть фильтров.',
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
        ],
      ),
    );
  }
}
