import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_shared/pairup_shared.dart';

/// Admin repository with the Cloud Function calls recorded instead of sent.
class FakeAdminRepository implements AdminRepository {
  FakeAdminRepository(this.db);

  final FakeFirebaseFirestore db;
  final banned = <String, bool>{};
  final deleted = <String>[];
  int totalUsers = 12480;

  @override
  Future<int> countUsers() async => totalUsers;

  @override
  Stream<List<DailyStats>> watchDailyStats({int days = 7}) => Stream.value(const [
    DailyStats(date: '2026-10-08', signups: 20, activeUsers: 3000, matches: 500),
    DailyStats(date: '2026-10-09', signups: 31, activeUsers: 3912, matches: 706),
  ]);

  @override
  Stream<List<AppUser>> watchUsers({int limit = 50}) => db
      .collection('users')
      .snapshots()
      .map((s) => [for (final doc in s.docs) AppUser.fromDoc(doc)]);

  @override
  Future<List<AppUser>> searchUsers(String query, {int limit = 25}) async {
    final all = await db.collection('users').get();
    return [
      for (final doc in all.docs)
        if ((doc.data()['name'] as String).startsWith(query)) AppUser.fromDoc(doc),
    ];
  }

  @override
  Future<void> banUser(String uid, {bool banned = true}) async => this.banned[uid] = banned;

  @override
  Future<void> deleteUser(String uid) async => deleted.add(uid);

  @override
  Future<void> setSuspended(String uid, {required bool suspended}) =>
      db.doc('users/$uid').update({'isActive': !suspended});

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuthRepository implements AuthRepository {
  AuthFailureReason? failure;

  @override
  Future<AdminRole> signInAdmin({required String email, required String password}) async {
    if (failure != null) throw AuthFailure(failure!);
    return AdminRole.moderator;
  }

  @override
  User? get currentUser => null;

  @override
  Stream<User?> authStateChanges() => Stream.value(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeFirebaseFirestore db;
  late FakeAdminRepository admin;
  late FakeAuthRepository auth;

  Future<void> saveUser(AppUser user) => db.doc('users/${user.id}').set(user.toFirestore());

  Future<void> saveReport(String id, {ReportStatus status = ReportStatus.open}) {
    return db.doc('reports/$id').set({
      'reporterId': 'aanya',
      'reportedId': 'rahul',
      'reason': 'fakeProfile',
      'details': 'photos appear taken from a public website.',
      'status': status.name,
      'createdAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 2))),
    });
  }

  setUp(() async {
    db = FakeFirebaseFirestore();
    admin = FakeAdminRepository(db);
    auth = FakeAuthRepository();
    await saveUser(const AppUser(id: 'rahul', name: 'Rahul', age: 29, profileComplete: true));
    await saveUser(
      const AppUser(id: 'aanya', name: 'Aanya', age: 26, city: 'Jaipur', profileComplete: true),
    );
  });

  List<Override> overrides(AdminRole role) => [
    firestoreProvider.overrideWithValue(db),
    adminRepositoryProvider.overrideWithValue(admin),
    authRepositoryProvider.overrideWithValue(auth),
    currentUidProvider.overrideWithValue('mod1'),
    adminRoleProvider.overrideWithValue(AsyncData(role)),
  ];

  Future<void> pump(
    WidgetTester tester,
    Widget screen, {
    AdminRole role = AdminRole.moderator,
    Size size = const Size(1200, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(role),
        child: MaterialApp(
          theme: PairUpTheme.light(),
          home: Scaffold(body: screen),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  test('AdminStrings.ago is short and human', () {
    final now = DateTime(2026, 10, 9, 12);
    expect(AdminStrings.ago(now.subtract(const Duration(seconds: 20)), now: now), 'just now');
    expect(AdminStrings.ago(now.subtract(const Duration(minutes: 5)), now: now), '5m ago');
    expect(AdminStrings.ago(now.subtract(const Duration(hours: 2)), now: now), '2h ago');
    expect(AdminStrings.ago(now.subtract(const Duration(days: 3)), now: now), '3d ago');
    expect(AdminStrings.ago(null), 'just now');
  });

  group('dashboard', () {
    testWidgets('shows the KPI cards, recent reports and the chart on a wide screen', (
      tester,
    ) async {
      await saveReport('r1');
      await pump(tester, const AdminDashboardScreen());

      expect(find.text('12,480'), findsOneWidget);
      expect(find.text('3,912'), findsOneWidget, reason: 'daily active is the latest day');
      expect(find.text('1,206'), findsOneWidget, reason: 'matches are summed over the week');
      expect(find.text('1'), findsOneWidget, reason: 'one open report');
      expect(find.text(AdminStrings.recentReports), findsOneWidget);
      expect(find.text('Rahul'), findsOneWidget);
      expect(find.text('Fake profile'), findsOneWidget);
      expect(find.text(AdminStrings.signupsPerDay), findsOneWidget);
    });

    testWidgets('stacks into two KPI columns on a phone', (tester) async {
      await pump(tester, const AdminDashboardScreen(), size: const Size(390, 1600));

      expect(find.byType(GridView), findsOneWidget);
      expect(find.text(AdminStrings.totalUsers), findsOneWidget);
      expect(find.text(AdminStrings.noReports), findsOneWidget);
    });

    testWidgets('the Review button opens the reports screen', (tester) async {
      await saveReport('r1');
      var opened = 0;
      await pump(tester, AdminDashboardScreen(onOpenReports: () => opened++));

      await tester.tap(find.text(AdminStrings.review));
      expect(opened, 1);
    });
  });

  group('reports', () {
    testWidgets('a moderator can dismiss a report', (tester) async {
      await saveReport('r1');
      await pump(tester, const AdminReportsScreen());

      expect(find.text('Rahul'), findsOneWidget);
      expect(find.textContaining('Reported by Aanya'), findsOneWidget);
      await tester.tap(find.text(AdminStrings.dismiss));
      await tester.pumpAndSettle();

      final report = (await db.doc('reports/r1').get()).data()!;
      expect(report['status'], 'closed');
      expect(report['action'], 'dismiss');
      expect(report['handledBy'], 'mod1');
      expect(find.text(AdminStrings.reportsEmpty), findsOneWidget);
    });

    testWidgets('banning asks for confirmation, then bans and closes the report', (tester) async {
      await saveReport('r1');
      await pump(tester, const AdminReportsScreen());

      await tester.tap(find.text(AdminStrings.ban));
      await tester.pumpAndSettle();
      expect(find.text(AdminStrings.banConfirmTitle('Rahul')), findsOneWidget);
      await tester.tap(find.text(AdminStrings.cancel));
      await tester.pumpAndSettle();
      expect(admin.banned, isEmpty);

      await tester.tap(find.text(AdminStrings.ban));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, AdminStrings.ban));
      await tester.pumpAndSettle();

      expect(admin.banned, {'rahul': true});
      expect((await db.doc('reports/r1').get()).data()!['action'], 'ban');
    });

    testWidgets('starting a review moves the report to In review', (tester) async {
      await saveReport('r1');
      await pump(tester, const AdminReportsScreen());

      await tester.tap(find.text(AdminStrings.startReview));
      await tester.pumpAndSettle();
      expect((await db.doc('reports/r1').get()).data()!['status'], 'inReview');

      await tester.tap(find.textContaining(AdminStrings.reportStatus(ReportStatus.inReview)));
      await tester.pumpAndSettle();
      expect(find.text('Rahul'), findsOneWidget);
    });

    testWidgets('a viewer sees the queue without action buttons', (tester) async {
      await saveReport('r1');
      await pump(tester, const AdminReportsScreen(), role: AdminRole.viewer);

      expect(find.text('Rahul'), findsOneWidget);
      expect(find.text(AdminStrings.ban), findsNothing);
      expect(find.text(AdminStrings.dismiss), findsNothing);
    });
  });

  group('users', () {
    testWidgets('lists users and narrows the list by first name', (tester) async {
      await pump(tester, const AdminUsersScreen());
      expect(find.text('Rahul'), findsOneWidget);
      expect(find.text('Aanya'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Aan');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text('Aanya'), findsOneWidget);
      expect(find.text('Rahul'), findsNothing);
    });

    testWidgets('a moderator can suspend a user from the detail screen', (tester) async {
      await pump(tester, const AdminUserDetailScreen(uid: 'rahul'));

      await tester.tap(find.text(AdminStrings.suspend));
      await tester.pumpAndSettle();

      expect((await db.doc('users/rahul').get()).data()!['isActive'], isFalse);
      expect(find.text(AdminStrings.restore), findsOneWidget);
    });

    testWidgets('deleting a user needs confirmation', (tester) async {
      await pump(tester, const AdminUserDetailScreen(uid: 'rahul'));

      await tester.tap(find.text(AdminStrings.deleteUser));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AdminStrings.delete));
      await tester.pumpAndSettle();

      expect(admin.deleted, ['rahul']);
    });

    testWidgets('a viewer cannot moderate a user', (tester) async {
      await pump(tester, const AdminUserDetailScreen(uid: 'rahul'), role: AdminRole.viewer);

      expect(find.text(AdminStrings.ban), findsNothing);
      expect(find.text(AdminStrings.noPermission), findsOneWidget);
    });
  });

  group('login', () {
    testWidgets('asks for both fields', (tester) async {
      await pump(tester, const AdminLoginScreen());
      await tester.tap(find.text(AdminStrings.signIn));
      await tester.pump();

      expect(find.text(AdminStrings.loginMissing), findsOneWidget);
    });

    testWidgets('explains when the account has no admin access', (tester) async {
      auth.failure = AuthFailureReason.notAnAdmin;
      await pump(tester, const AdminLoginScreen());

      await tester.enterText(find.widgetWithText(TextField, AdminStrings.email), 'x@example.com');
      await tester.enterText(find.widgetWithText(TextField, AdminStrings.password), 'secret');
      await tester.tap(find.text(AdminStrings.signIn));
      await tester.pumpAndSettle();

      expect(find.text(AdminStrings.authError(AuthFailureReason.notAnAdmin)), findsOneWidget);
    });
  });
}
