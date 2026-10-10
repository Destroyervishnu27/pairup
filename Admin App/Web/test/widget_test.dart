import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_admin_web/app/router.dart';
import 'package:pairup_admin_web/app/strings.dart';
import 'package:pairup_admin_web/features/settings/presentation/settings_screen.dart';
import 'package:pairup_admin_web/widgets/admin_shell.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  group('adminRedirect', () {
    String? go(AdminSessionStatus status, String location, {AdminRole? role}) =>
        adminRedirect(status: status, role: role, location: location);

    test('waits on the loading page while the session loads', () {
      expect(go(AdminSessionStatus.loading, Routes.dashboard), Routes.loading);
      expect(go(AdminSessionStatus.loading, Routes.loading), isNull);
    });

    test('signed-out visitors only see the login page', () {
      expect(go(AdminSessionStatus.signedOut, Routes.dashboard), Routes.login);
      expect(go(AdminSessionStatus.signedOut, Routes.settings), Routes.login);
      expect(go(AdminSessionStatus.signedOut, Routes.login), isNull);
    });

    test('an admin leaves login for the dashboard', () {
      const role = AdminRole.moderator;
      expect(go(AdminSessionStatus.ready, Routes.login, role: role), Routes.dashboard);
      expect(go(AdminSessionStatus.ready, '/', role: role), Routes.dashboard);
      expect(go(AdminSessionStatus.ready, Routes.reports, role: role), isNull);
    });

    test('only a superAdmin reaches notifications, settings and admin users', () {
      for (final route in Routes.superAdminOnly) {
        expect(go(AdminSessionStatus.ready, route, role: AdminRole.moderator), Routes.dashboard);
        expect(go(AdminSessionStatus.ready, route, role: AdminRole.viewer), Routes.dashboard);
        expect(go(AdminSessionStatus.ready, route, role: AdminRole.superAdmin), isNull);
      }
    });
  });

  group('parseSettings', () {
    AdminSettings? parse({
      String limit = '50',
      String age = '18',
      String version = '',
      String words = '',
    }) {
      return parseSettings(
        dailyLikeLimit: limit,
        minAge: age,
        minAppVersion: version,
        bannedWords: words,
      );
    }

    test('reads valid values and tidies the banned words', () {
      final settings = parse(limit: '80', age: '21', version: '1.2.0', words: 'Spam\n\n scam \nspam');
      expect(settings!.dailyLikeLimit, 80);
      expect(settings.minAge, 21);
      expect(settings.minAppVersion, '1.2.0');
      expect(settings.bannedWords, ['scam', 'spam']);
    });

    test('never accepts a minimum age under 18', () {
      expect(parse(age: '17'), isNull);
      expect(parse(age: ''), isNull);
    });

    test('rejects a malformed version and a missing like limit', () {
      expect(parse(version: '1.2'), isNull);
      expect(parse(version: 'v1.2.0'), isNull);
      expect(parse(limit: ''), isNull);
      expect(parse(limit: '0'), isNotNull);
    });
  });

  group('AdminShell', () {
    Future<void> pump(WidgetTester tester, AdminRole role, {Size size = const Size(1280, 800)}) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      return tester.pumpWidget(
        ProviderScope(
          overrides: [
            adminRoleProvider.overrideWithValue(AsyncData(role)),
            reportsByStatusProvider(ReportStatus.open).overrideWithValue(
              const AsyncData([
                Report(reporterId: 'a', reportedId: 'b', reason: ReportReason.spam),
                Report(reporterId: 'c', reportedId: 'd', reason: ReportReason.other),
              ]),
            ),
          ],
          child: MaterialApp(
            theme: PairUpTheme.light(),
            home: const AdminShell(location: Routes.dashboard, child: Text('page')),
          ),
        ),
      );
    }

    testWidgets('a superAdmin sees every section and the open report count', (tester) async {
      await pump(tester, AdminRole.superAdmin);

      for (final label in [
        AdminStrings.dashboard,
        AdminStrings.users,
        AdminStrings.reports,
        AdminStrings.verifications,
        AdminStrings.photoReview,
        Strings.matches,
        Strings.notifications,
        Strings.settings,
        Strings.adminUsers,
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(find.text('2'), findsOneWidget);
      expect(find.text(Strings.signedInAs(Strings.roleSuperAdmin)), findsOneWidget);
      expect(find.text('page'), findsOneWidget);
    });

    testWidgets('a moderator does not see the superAdmin sections', (tester) async {
      await pump(tester, AdminRole.moderator);

      expect(find.text(AdminStrings.reports), findsOneWidget);
      expect(find.text(Strings.notifications), findsNothing);
      expect(find.text(Strings.settings), findsNothing);
      expect(find.text(Strings.adminUsers), findsNothing);
    });

    testWidgets('a narrow screen puts the menu in a drawer', (tester) async {
      await pump(tester, AdminRole.moderator, size: const Size(420, 800));

      expect(find.text(AdminStrings.users), findsNothing);
      await tester.tap(find.byTooltip(Strings.openMenu));
      await tester.pumpAndSettle();
      expect(find.text(AdminStrings.users), findsOneWidget);
    });
  });
}
