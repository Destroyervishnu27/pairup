import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_admin_mobile/app/app.dart';
import 'package:pairup_admin_mobile/app/router.dart';
import 'package:pairup_admin_mobile/app/strings.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  group('adminRedirect', () {
    String? go(AdminSessionStatus status, String location) =>
        adminRedirect(status: status, location: location);

    test('waits on the loading page while the session loads', () {
      expect(go(AdminSessionStatus.loading, Routes.home), Routes.loading);
      expect(go(AdminSessionStatus.loading, Routes.loading), isNull);
    });

    test('signed-out visitors only see the login page', () {
      expect(go(AdminSessionStatus.signedOut, Routes.reports), Routes.login);
      expect(go(AdminSessionStatus.signedOut, Routes.login), isNull);
    });

    test('an admin leaves login for Home and stays on app routes', () {
      expect(go(AdminSessionStatus.ready, Routes.login), Routes.home);
      expect(go(AdminSessionStatus.ready, Routes.users), isNull);
      expect(go(AdminSessionStatus.ready, Routes.verifications), isNull);
    });
  });

  group('app', () {
    // The screens' data is replaced with fixed values; no Firebase is touched.
    List<Override> overrides(AdminSessionStatus status) => [
      adminSessionProvider.overrideWithValue(status),
      adminRoleProvider.overrideWithValue(const AsyncData(AdminRole.moderator)),
      reportsByStatusProvider(ReportStatus.open).overrideWithValue(
        const AsyncData([
          Report(reporterId: 'a', reportedId: 'b', reason: ReportReason.spam),
        ]),
      ),
      dashboardSummaryProvider.overrideWithValue(
        const AsyncData(
          DashboardSummary(
            totalUsers: 12480,
            dailyActive: 3912,
            newMatches: 1206,
            openReports: 1,
            days: [],
          ),
        ),
      ),
      recentReportsProvider.overrideWithValue(const AsyncData([])),
      adminUsersProvider.overrideWithValue(const AsyncData([])),
      pendingVerificationsProvider.overrideWithValue(const AsyncData([])),
      pendingPhotoReviewsProvider.overrideWithValue(const AsyncData([])),
    ];

    Future<void> pump(WidgetTester tester, AdminSessionStatus status) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(overrides: overrides(status), child: const PairUpAdminApp()),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows the login screen when signed out', (tester) async {
      await pump(tester, AdminSessionStatus.signedOut);

      expect(find.byType(AdminLoginScreen), findsOneWidget);
    });

    testWidgets('an admin lands on Home with the four tabs', (tester) async {
      await pump(tester, AdminSessionStatus.ready);

      expect(find.byType(AdminDashboardScreen), findsOneWidget);
      expect(find.text('12,480'), findsOneWidget);
      for (final tab in [
        AdminStrings.home,
        AdminStrings.users,
        AdminStrings.reports,
        AdminStrings.more,
      ]) {
        expect(find.text(tab), findsWidgets, reason: tab);
      }
    });

    testWidgets('the tabs switch screens', (tester) async {
      await pump(tester, AdminSessionStatus.ready);

      await tester.tap(find.text(AdminStrings.users).last);
      await tester.pumpAndSettle();
      expect(find.byType(AdminUsersScreen), findsOneWidget);

      await tester.tap(find.text(AdminStrings.more).last);
      await tester.pumpAndSettle();
      expect(find.text(AdminStrings.verifications), findsOneWidget);
      expect(find.text(AdminStrings.photoReview), findsOneWidget);
      expect(find.text(Strings.signedInAs(Strings.roleModerator)), findsOneWidget);
    });

    testWidgets('More opens the verification queue', (tester) async {
      await pump(tester, AdminSessionStatus.ready);
      await tester.tap(find.text(AdminStrings.more).last);
      await tester.pumpAndSettle();

      await tester.tap(find.text(AdminStrings.verifications));
      await tester.pumpAndSettle();

      expect(find.byType(AdminVerificationsScreen), findsOneWidget);
      expect(find.text(AdminStrings.verificationsEmpty), findsOneWidget);
    });
  });
}
