import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../app/router.dart';
import '../app/strings.dart';

/// One entry of the sidebar.
class _NavItem {
  const _NavItem(this.route, this.label, this.icon, {this.superAdminOnly = false});

  final String route;
  final String label;
  final IconData icon;
  final bool superAdminOnly;
}

const _navItems = [
  _NavItem(Routes.dashboard, AdminStrings.dashboard, Icons.dashboard_rounded),
  _NavItem(Routes.users, AdminStrings.users, Icons.people_alt_outlined),
  _NavItem(Routes.reports, AdminStrings.reports, Icons.flag_outlined),
  _NavItem(Routes.verifications, AdminStrings.verifications, Icons.verified_outlined),
  _NavItem(Routes.photoReview, AdminStrings.photoReview, Icons.photo_library_outlined),
  _NavItem(Routes.matches, Strings.matches, Icons.favorite_border_rounded),
  _NavItem(
    Routes.notifications,
    Strings.notifications,
    Icons.campaign_outlined,
    superAdminOnly: true,
  ),
  _NavItem(Routes.settings, Strings.settings, Icons.settings_outlined, superAdminOnly: true),
  _NavItem(
    Routes.adminUsers,
    Strings.adminUsers,
    Icons.admin_panel_settings_outlined,
    superAdminOnly: true,
  ),
];

String _roleLabel(AdminRole role) => switch (role) {
  AdminRole.superAdmin => Strings.roleSuperAdmin,
  AdminRole.moderator => Strings.roleModerator,
  AdminRole.viewer => Strings.roleViewer,
};

/// Frame of the admin panel: an ink sidebar on wide screens, a drawer with a
/// top bar on narrow ones, and the current page beside it.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.location, required this.child});

  /// Path of the current route, used to highlight the active item.
  final String location;
  final Widget child;

  /// Below this width the sidebar turns into a drawer.
  static const _wide = 900.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(adminRoleProvider).value;
    final isWide = MediaQuery.sizeOf(context).width >= _wide;
    final sidebar = _Sidebar(location: location, role: role);

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(width: 248, child: sidebar),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const PairUpLogo(size: 28, showWordmark: true),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded),
            tooltip: Strings.openMenu,
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: Drawer(backgroundColor: PairUpColors.ink, child: sidebar),
      body: child,
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.location, required this.role});

  final String location;
  final AdminRole? role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final openReports = ref.watch(reportsByStatusProvider(ReportStatus.open)).value?.length ?? 0;
    final isSuperAdmin = role?.isSuperAdmin ?? false;

    return ColoredBox(
      color: PairUpColors.ink,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Row(
                children: [
                  const PairUpLogo(size: 34),
                  const SizedBox(width: 10),
                  Text(
                    'PairUp',
                    style: PairUpTextStyles.title.copyWith(color: PairUpColors.onBrand),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AdminStrings.adminBadge,
                    style: PairUpTextStyles.caption.copyWith(
                      color: PairUpColors.onBrand.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final item in _navItems)
                    if (!item.superAdminOnly || isSuperAdmin)
                      _SidebarTile(
                        item: item,
                        isActive: location.startsWith(item.route),
                        badge: item.route == Routes.reports ? openReports : 0,
                      ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (role != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 6),
                      child: Text(
                        Strings.signedInAs(_roleLabel(role!)),
                        style: PairUpTextStyles.caption.copyWith(
                          color: PairUpColors.onBrand.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  TextButton.icon(
                    onPressed: () => ref.read(authRepositoryProvider).signOut(),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: const Text(AdminStrings.signOut),
                    style: TextButton.styleFrom(
                      foregroundColor: PairUpColors.onBrand.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({required this.item, required this.isActive, required this.badge});

  final _NavItem item;
  final bool isActive;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? PairUpColors.onBrand
        : PairUpColors.onBrand.withValues(alpha: 0.75);
    final radius = BorderRadius.circular(14);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: isActive ? PairUpColors.brandGradient : null,
            borderRadius: radius,
          ),
          child: InkWell(
            onTap: () {
              // Close the drawer on narrow screens before moving on.
              final scaffold = Scaffold.maybeOf(context);
              if (scaffold?.isDrawerOpen ?? false) Navigator.of(context).pop();
              context.go(item.route);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Icon(item.icon, size: 20, color: color),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.label,
                      style: PairUpTextStyles.body.copyWith(
                        color: color,
                        fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  if (badge > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: PairUpColors.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        style: PairUpTextStyles.caption.copyWith(
                          color: PairUpColors.onBrand,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
