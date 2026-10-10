import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../features/more/presentation/more_screen.dart';
import '../widgets/admin_tab_shell.dart';

/// Route paths of the admin mobile app.
abstract final class Routes {
  static const loading = '/loading';
  static const login = '/login';
  static const home = '/home';
  static const users = '/users';
  static const reports = '/reports';
  static const more = '/more';
  static const verifications = '/more/verifications';
  static const photoReview = '/more/photo-review';
}

/// Where to send an admin from [location]; null to stay.
String? adminRedirect({required AdminSessionStatus status, required String location}) {
  switch (status) {
    case AdminSessionStatus.loading:
      return location == Routes.loading ? null : Routes.loading;
    case AdminSessionStatus.signedOut:
      return location == Routes.login ? null : Routes.login;
    case AdminSessionStatus.ready:
      final leaving = location == Routes.login || location == Routes.loading || location == '/';
      return leaving ? Routes.home : null;
  }
}

/// Wraps a shared admin screen, which has no Scaffold of its own, in a page.
Widget _page(Widget body) => Scaffold(body: SafeArea(child: body));

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref
    ..listen(adminSessionProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: Routes.home,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refresh,
    redirect: (_, state) =>
        adminRedirect(status: ref.read(adminSessionProvider), location: state.matchedLocation),
    routes: [
      GoRoute(
        path: Routes.loading,
        builder: (_, _) => const Scaffold(body: LoadingView()),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const AdminLoginScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AdminTabShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, _) =>
                    _page(AdminDashboardScreen(onOpenReports: () => context.go(Routes.reports))),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.users, builder: (_, _) => _page(const AdminUsersScreen())),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.reports, builder: (_, _) => _page(const AdminReportsScreen())),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.more,
                builder: (_, _) => const MoreScreen(),
                routes: [
                  GoRoute(
                    path: 'verifications',
                    builder: (_, _) => Scaffold(
                      appBar: AppBar(),
                      body: const AdminVerificationsScreen(),
                    ),
                  ),
                  GoRoute(
                    path: 'photo-review',
                    builder: (_, _) => Scaffold(
                      appBar: AppBar(),
                      body: const AdminPhotoReviewScreen(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
