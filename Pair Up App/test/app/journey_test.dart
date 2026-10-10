import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_app/app/analytics.dart';
import 'package:pairup_app/app/app.dart';
import 'package:pairup_app/app/app_info.dart';
import 'package:pairup_app/app/session.dart';
import 'package:pairup_app/app/strings.dart';
import 'package:pairup_app/features/chat/presentation/chat_screen.dart';
import 'package:pairup_app/features/discover/presentation/discover_screen.dart';
import 'package:pairup_app/features/matches/presentation/match_screen.dart';
import 'package:pairup_app/widgets/update_required_screen.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../fakes.dart';

/// Records the analytics events instead of sending them.
class RecordingAnalytics implements Analytics {
  final events = <String>[];

  @override
  void signUp() => events.add('sign_up');

  @override
  void profileComplete() => events.add('profile_complete');

  @override
  void swipe(String direction) => events.add('swipe:$direction');

  @override
  void match() => events.add('match');

  @override
  void messageSent() => events.add('message_sent');
}

void main() {
  test('AppInfo.version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final declared = RegExp(r'^version:\s*([^\s+]+)', multiLine: true).firstMatch(pubspec)!.group(1);
    expect(AppInfo.version, declared);
  });

  group('version gate', () {
    testWidgets('blocks the app when the minimum version is newer', (tester) async {
      await tester.pumpWidget(
        testApp(
          auth: FakeAuthRepository(),
          status: SessionStatus.ready,
          settings: const AdminSettings(minAppVersion: '99.0.0'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(UpdateRequiredScreen), findsOneWidget);
      expect(find.text(Strings.updateRequiredTitle), findsOneWidget);
      expect(find.byType(DiscoverScreen), findsNothing);
    });

    testWidgets('lets a current build through', (tester) async {
      await tester.pumpWidget(
        testApp(
          auth: FakeAuthRepository(),
          status: SessionStatus.ready,
          settings: const AdminSettings(minAppVersion: AppInfo.version),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(UpdateRequiredScreen), findsNothing);
      expect(find.byType(DiscoverScreen), findsOneWidget);
    });
  });

  // The main journey with Firebase replaced by fakes: a signed-in user likes
  // someone on Discover, the match arrives (written here as the onSwipeCreated
  // Function would write it), the match screen opens, and they send a message.
  testWidgets('swipe, match and first message', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final db = FakeFirebaseFirestore();
    final analytics = RecordingAnalytics();
    final location = UserLocation.from(latitude: 26.91, longitude: 75.79);

    AppUser person(String id, String name, Gender gender) => AppUser(
      id: id,
      name: name,
      age: 27,
      gender: gender,
      interestedIn: [gender == Gender.man ? Gender.woman : Gender.man],
      interests: const ['Coffee', 'Travel', 'Music'],
      geopoint: location.approximate,
      geohash: location.geohash,
      profileComplete: true,
    );

    final me = person('me', 'Vishnu', Gender.man);
    final aanya = person('aanya', 'Aanya', Gender.woman);
    await db.doc('users/me').set(me.toFirestore());
    await db.doc('users/aanya').set(aanya.toFirestore());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          firestoreProvider.overrideWithValue(db),
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
          sessionStatusProvider.overrideWithValue(SessionStatus.ready),
          currentUidProvider.overrideWithValue('me'),
          currentUserProfileProvider.overrideWithValue(AsyncData(me)),
          currentPrivateProfileProvider.overrideWithValue(const AsyncData(PrivateProfile())),
          appSettingsProvider.overrideWithValue(const AsyncData(AdminSettings())),
          analyticsProvider.overrideWithValue(analytics),
          // Push needs a device; registration is skipped by reporting no permission.
          pushGatewayOverride,
        ],
        child: const PairUpApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Discover shows Aanya; like her.
    expect(find.text('Aanya, 27'), findsOneWidget);
    await tester.tap(find.byTooltip(Strings.like));
    await tester.pumpAndSettle();
    expect((await db.doc('users/me/swipes/aanya').get()).data()!['direction'], 'like');

    // 2. The Function creates the match; the app celebrates it.
    await db.doc('matches/aanya_me').set({
      'users': ['aanya', 'me'],
      'isActive': true,
      'createdAt': Timestamp.now(),
      'lastMessage': null,
      'lastMessageAt': Timestamp.now(),
      'unread': {'aanya': 0, 'me': 0},
      'typing': <String, dynamic>{},
    });
    await tester.pumpAndSettle();
    expect(find.byType(MatchScreen), findsOneWidget);
    expect(find.text(Strings.matchSubtitle('Aanya')), findsOneWidget);

    // 3. Send the first message.
    await tester.tap(find.text(Strings.sendMessage));
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Hi Aanya!');
    await tester.pump();
    await tester.tap(find.bySemanticsLabel(Strings.send));
    await tester.pumpAndSettle();

    final messages = (await db.collection('matches/aanya_me/messages').get()).docs;
    expect(messages.single.data()['text'], 'Hi Aanya!');
    expect(find.text('Hi Aanya!'), findsOneWidget);

    expect(analytics.events, ['swipe:like', 'match', 'message_sent']);
  });
}
