import 'package:flutter/material.dart';

import '../../core/widgets/app_widgets.dart';
import '../../domain/entities/app_entities.dart';
import '../../features/admin/presentation/admin_dashboard_page.dart';
import '../../features/bookings/presentation/bookings_page.dart';
import '../../features/cart/presentation/cart_page.dart';
import '../../features/catalog/presentation/catalog_page.dart';
import '../../features/chats/presentation/chats_page.dart';
import '../../features/favorites/presentation/favorites_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/notifications/presentation/notifications_page.dart';
import '../../features/partner/presentation/become_partner_page.dart';
import '../../features/partner/presentation/partner_dashboard_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/service_detail/presentation/service_detail_page.dart';
import '../di/app_scope.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.scope});

  final AppScope scope;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  int _refreshToken = 0;
  int _catalogRequestKey = 0;
  String? _catalogSearch;
  String? _catalogCategoryLabel;

  AppUserRole get _role =>
      appUserRoleFromString(widget.scope.session.profile?.role);

  void _openCatalog(String? searchQuery, String? categoryLabel) {
    setState(() {
      _selectedIndex = 1;
      _catalogSearch = searchQuery;
      _catalogCategoryLabel = categoryLabel;
      _catalogRequestKey++;
    });
  }

  Future<void> _openService(String serviceId) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            ServiceDetailPage(scope: widget.scope, serviceId: serviceId),
      ),
    );
    if (changed == true && mounted) {
      setState(() => _refreshToken++);
    }
  }

  Future<void> _openCart() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => CartPage(scope: widget.scope)),
    );
    if (changed == true && mounted) {
      setState(() => _refreshToken++);
    }
  }

  Future<void> _openNotifications() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => NotificationsPage(scope: widget.scope)),
    );
    if (changed == true && mounted) {
      setState(() => _refreshToken++);
    }
  }

  Future<void> _openChats({String? partnerId}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ChatsPage(scope: widget.scope, initialPartnerId: partnerId),
      ),
    );
  }

  Future<void> _openBecomePartner() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BecomePartnerPage(scope: widget.scope)),
    );
    if (mounted) {
      setState(() => _refreshToken++);
    }
  }

  List<_ShellTab> _buildTabs() {
    final commonHome = HomePage(
      scope: widget.scope,
      refreshToken: _refreshToken,
      onOpenService: _openService,
      onOpenCatalog: _openCatalog,
    );
    final commonCatalog = CatalogPage(
      scope: widget.scope,
      refreshToken: _refreshToken,
      catalogRequestKey: _catalogRequestKey,
      initialSearch: _catalogSearch,
      initialCategoryLabel: _catalogCategoryLabel,
      onOpenService: _openService,
    );

    switch (_role) {
      case AppUserRole.partner:
        return [
          _ShellTab(
            title: 'Главная',
            destination: const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Главная',
            ),
            page: commonHome,
          ),
          _ShellTab(
            title: 'Каталог',
            destination: const NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search_rounded),
              label: 'Каталог',
            ),
            page: commonCatalog,
          ),
          _ShellTab(
            title: 'Партнер',
            destination: const NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront_rounded),
              label: 'Партнер',
            ),
            page: PartnerDashboardPage(
              scope: widget.scope,
              refreshToken: _refreshToken,
            ),
          ),
          _ShellTab(
            title: 'Профиль',
            destination: const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Профиль',
            ),
            page: ProfilePage(
              scope: widget.scope,
              refreshToken: _refreshToken,
              onOpenNotifications: _openNotifications,
              onOpenChats: _openChats,
              onOpenCart: _openCart,
            ),
          ),
        ];
      case AppUserRole.admin:
        return [
          _ShellTab(
            title: 'Главная',
            destination: const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Главная',
            ),
            page: commonHome,
          ),
          _ShellTab(
            title: 'Каталог',
            destination: const NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search_rounded),
              label: 'Каталог',
            ),
            page: commonCatalog,
          ),
          _ShellTab(
            title: 'Админ',
            destination: const NavigationDestination(
              icon: Icon(Icons.admin_panel_settings_outlined),
              selectedIcon: Icon(Icons.admin_panel_settings_rounded),
              label: 'Админ',
            ),
            page: AdminDashboardPage(
              scope: widget.scope,
              refreshToken: _refreshToken,
            ),
          ),
          _ShellTab(
            title: 'Профиль',
            destination: const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Профиль',
            ),
            page: ProfilePage(
              scope: widget.scope,
              refreshToken: _refreshToken,
              onOpenNotifications: _openNotifications,
              onOpenChats: _openChats,
              onOpenCart: _openCart,
            ),
          ),
        ];
      case AppUserRole.user:
        return [
          _ShellTab(
            title: 'Главная',
            destination: const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Главная',
            ),
            page: commonHome,
          ),
          _ShellTab(
            title: 'Каталог',
            destination: const NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search_rounded),
              label: 'Каталог',
            ),
            page: commonCatalog,
          ),
          _ShellTab(
            title: 'Избранное',
            destination: const NavigationDestination(
              icon: Icon(Icons.favorite_border_rounded),
              selectedIcon: Icon(Icons.favorite_rounded),
              label: 'Избранное',
            ),
            page: FavoritesPage(
              scope: widget.scope,
              refreshToken: _refreshToken,
              onOpenService: _openService,
            ),
          ),
          _ShellTab(
            title: 'Бронь',
            destination: const NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Бронь',
            ),
            page: BookingsPage(
              scope: widget.scope,
              refreshToken: _refreshToken,
            ),
          ),
          _ShellTab(
            title: 'Профиль',
            destination: const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Профиль',
            ),
            page: ProfilePage(
              scope: widget.scope,
              refreshToken: _refreshToken,
              onOpenNotifications: _openNotifications,
              onOpenChats: _openChats,
              onOpenCart: _openCart,
              onOpenBecomePartner: _openBecomePartner,
            ),
          ),
        ];
    }
  }

  List<Widget> _buildActions() {
    switch (_role) {
      case AppUserRole.admin:
        return [
          IconButton(
            onPressed: _openNotifications,
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Уведомления',
          ),
        ];
      case AppUserRole.partner:
        return [
          IconButton(
            onPressed: _openNotifications,
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Уведомления',
          ),
          IconButton(
            onPressed: _openChats,
            icon: const Icon(Icons.forum_outlined),
            tooltip: 'Чаты',
          ),
        ];
      case AppUserRole.user:
        return [
          IconButton(
            onPressed: _openNotifications,
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Уведомления',
          ),
          IconButton(
            onPressed: _openChats,
            icon: const Icon(Icons.forum_outlined),
            tooltip: 'Чаты',
          ),
          IconButton(
            onPressed: _openCart,
            icon: const Icon(Icons.shopping_bag_outlined),
            tooltip: 'Корзина',
          ),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _buildTabs();
    final safeIndex = _selectedIndex >= tabs.length
        ? tabs.length - 1
        : _selectedIndex;

    if (safeIndex != _selectedIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() => _selectedIndex = safeIndex);
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BrandMark(),
            Text(
              tabs[safeIndex].title,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.black54),
            ),
          ],
        ),
        toolbarHeight: 72,
        actions: _buildActions(),
      ),
      body: AppGradientBackground(
        child: IndexedStack(
          index: safeIndex,
          children: tabs.map((tab) => tab.page).toList(),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: tabs.map((tab) => tab.destination).toList(),
      ),
    );
  }
}

class _ShellTab {
  const _ShellTab({
    required this.title,
    required this.destination,
    required this.page,
  });

  final String title;
  final NavigationDestination destination;
  final Widget page;
}
