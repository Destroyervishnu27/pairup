import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../features/admin_users/presentation/admin_users_screen.dart';
import '../features/matches/presentation/matches_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../widgets/admin_shell.dart';

/// Route paths of the admin web panel.
abstract final class Routes {
  static const loading = '/loading';
  static const login = '/login';
  static const dashboard = '/dashboard';
  static const users = '/users';
  static const reports = '/reports';
  static const verifications = '/verifications';
  static const photoReview = '/photo-review';
  static const matches = '/matches';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const adminUsers = '/admins';

  /// Pages only a superAdmin may open.
  static const superAdminOnly = [notifications, settings, adminUsers];
}

/// Where to send an admin from [location]; null to stay.
String? adminRedirect({
  required AdminSessionStatus status,
  required AdminRole? role,
  required String location,
}) {
  switch (status) {
    case AdminSessionStatus.loading:
      return location == Routes.loading ? null : Routes.loading;
    case AdminSessionStatus.signedOut:
      return location == Routes.login ? null : Routes.login;
    case AdminSessionStatus.ready:
      if (location == Routes.login || location == Routes.loading || location == '/') {
        return Routes.dashboard;
      }
      final restricted = Routes.superAdminOnly.any(location.startsWith);
      return restricted && !(role?.isSuperAdmin ?? false) ? Routes.dashboard : null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref
    ..listen(adminSessionProvider, (_, _) => refresh.value++)
    ..listen(adminRoleProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  GoRoute page(String path, Widget screen) => GoRoute(
    path: path,
    // Pages swap in place inside the shell, without a slide animation.
    pageBuilder: (_, state) => NoTransitionPage(key: state.pageKey, child: screen),
  );

  return GoRouter(
    initialLocation: Routes.dashboard,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refresh,
    redirect: (_, state) => adminRedirect(
      status: ref.read(adminSessionProvider),
      role: ref.read(adminRoleProvider).value,
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: Routes.loading,
        builder: (_, _) => const Scaffold(body: LoadingView()),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const AdminLoginScreen()),
      ShellRoute(
        builder: (_, state, child) => AdminShell(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: Routes.dashboard,
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: AdminDashboardScreen(onOpenReports: () => context.go(Routes.reports)),
            ),
          ),
          page(Routes.users, const AdminUsersScreen()),
          page(Routes.reports, const AdminReportsScreen()),
          page(Routes.verifications, const AdminVerificationsScreen()),
          page(Routes.photoReview, const AdminPhotoReviewScreen()),
          page(Routes.matches, const MatchesScreen()),
          page(Routes.notifications, const NotificationsScreen()),
          page(Routes.settings, const SettingsScreen()),
          page(Routes.adminUsers, const AdminAccountsScreen()),
        ],
      ),
    ],
  );
});
