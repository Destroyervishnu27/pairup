import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_app/app/strings.dart';
import 'package:pairup_app/features/discover/presentation/profile_detail_screen.dart';
import 'package:pairup_app/features/safety/application/safety_controller.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  late FakeFirebaseFirestore db;

  const viewer = AppUser(id: 'viewer', name: 'Vishnu', age: 27, profileComplete: true);
  const other = AppUser(
    id: 'aanya',
    name: 'Aanya',
    age: 26,
    bio: 'Mountains over beaches.',
    interests: ['Coffee', 'Travel'],
    job: 'UX Designer',
    city: 'Jaipur',
    isVerified: true,
    profileComplete: true,
  );

  setUp(() async {
    db = FakeFirebaseFirestore();
    await db.doc('users/aanya').set(other.toFirestore());
  });

  ProviderContainer container() {
    final container = ProviderContainer(
      overrides: [
        firestoreProvider.overrideWithValue(db),
        currentUidProvider.overrideWithValue('viewer'),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('SafetyController', () {
    test('report files an open report with the match for context', () async {
      final sent = await container()
          .read(safetyControllerProvider)
          .report(
            reportedId: 'aanya',
            reason: ReportReason.spam,
            details: 'Keeps sending links',
            matchId: 'aanya_viewer',
          );

      expect(sent, isTrue);
      final report = (await db.collection('reports').get()).docs.single.data();
      expect(report['reporterId'], 'viewer');
      expect(report['reportedId'], 'aanya');
      expect(report['reason'], 'spam');
      expect(report['status'], 'open');
      expect(report['matchId'], 'aanya_viewer');
    });

    test('block hides the user and ends an existing match', () async {
      await db.doc('matches/aanya_viewer').set({
        'users': ['aanya', 'viewer'],
        'isActive': true,
      });

      expect(await container().read(safetyControllerProvider).block('aanya'), isTrue);

      expect((await db.doc('blocks/viewer_aanya').get()).exists, isTrue);
      expect((await db.doc('matches/aanya_viewer').get()).data()!['isActive'], isFalse);
    });

    test('block works when there is no match', () async {
      expect(await container().read(safetyControllerProvider).block('aanya'), isTrue);
      expect((await db.doc('blocks/viewer_aanya').get()).exists, isTrue);
      expect((await db.doc('matches/aanya_viewer').get()).exists, isFalse);
    });

    test('unmatch deactivates the match', () async {
      await db.doc('matches/aanya_viewer').set({
        'users': ['aanya', 'viewer'],
        'isActive': true,
      });

      expect(await container().read(safetyControllerProvider).unmatch('aanya_viewer'), isTrue);
      expect((await db.doc('matches/aanya_viewer').get()).data()!['isActive'], isFalse);
    });
  });

  group('ProfileDetailScreen', () {
    Widget wrap(String uid) {
      return ProviderScope(
        overrides: [
          firestoreProvider.overrideWithValue(db),
          currentUidProvider.overrideWithValue('viewer'),
          currentUserProfileProvider.overrideWithValue(const AsyncData(viewer)),
        ],
        child: MaterialApp(theme: PairUpTheme.light(), home: ProfileDetailScreen(uid: uid)),
      );
    }

    testWidgets('shows name, age, job, city, bio and interests', (tester) async {
      await tester.pumpWidget(wrap('aanya'));
      await tester.pumpAndSettle();

      expect(find.text('Aanya, 26'), findsOneWidget);
      expect(find.text('UX Designer · Jaipur'), findsOneWidget);
      expect(find.text('Mountains over beaches.'), findsOneWidget);
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
    });

    testWidgets('says so when the profile does not exist', (tester) async {
      await tester.pumpWidget(wrap('nobody'));
      await tester.pumpAndSettle();

      expect(find.text(Strings.profileUnavailable), findsOneWidget);
    });

    testWidgets('a report can be sent from the menu', (tester) async {
      await tester.pumpWidget(wrap('aanya'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(Strings.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.report));
      await tester.pumpAndSettle();

      expect(find.text(Strings.reportTitle), findsOneWidget);
      await tester.tap(find.text(Strings.reasonFakeProfile));
      await tester.pump();
      await tester.tap(find.text(Strings.sendReport));
      await tester.pumpAndSettle();

      final report = (await db.collection('reports').get()).docs.single.data();
      expect(report['reason'], 'fakeProfile');
      expect(find.text(Strings.reportSent), findsOneWidget);
    });

    testWidgets('blocking asks for confirmation first', (tester) async {
      await tester.pumpWidget(wrap('aanya'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(Strings.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.block));
      await tester.pumpAndSettle();
      expect(find.text(Strings.blockTitle('Aanya')), findsOneWidget);

      await tester.tap(find.text(Strings.cancel));
      await tester.pumpAndSettle();
      expect((await db.collection('blocks').get()).docs, isEmpty);

      await tester.tap(find.byTooltip(Strings.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.block));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, Strings.block));
      await tester.pumpAndSettle();

      expect((await db.doc('blocks/viewer_aanya').get()).exists, isTrue);
    });
  });
}
