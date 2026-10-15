import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_app/app/strings.dart';
import 'package:pairup_app/app/time_format.dart';
import 'package:pairup_app/features/chat/presentation/chat_screen.dart';
import 'package:pairup_app/features/matches/application/matches_providers.dart';
import 'package:pairup_app/features/matches/presentation/match_screen.dart';
import 'package:pairup_app/features/matches/presentation/matches_screen.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  late FakeFirebaseFirestore db;

  const me = AppUser(id: 'me', name: 'Vishnu', age: 27, profileComplete: true);

  Future<void> saveUser(String id, String name) =>
      db.doc('users/$id').set(AppUser(id: id, name: name, age: 26).toFirestore());

  Future<void> saveMatch(
    String otherId, {
    String? lastMessage,
    DateTime? lastMessageAt,
    int unread = 0,
    bool isActive = true,
  }) {
    final at = Timestamp.fromDate(lastMessageAt ?? DateTime(2026, 10, 9, 18, 12));
    final users = [otherId, 'me']..sort();
    return db.doc('matches/${matchIdFor('me', otherId)}').set({
      'users': users,
      'isActive': isActive,
      'createdAt': at,
      'lastMessage': lastMessage,
      'lastMessageAt': at,
      'unread': {'me': unread, otherId: 0},
      'typing': <String, dynamic>{},
    });
  }

  Future<void> saveMessage(String matchId, String id, String senderId, String text, int minute) {
    return db.doc('matches/$matchId/messages/$id').set({
      'senderId': senderId,
      'text': text,
      'createdAt': Timestamp.fromDate(DateTime(2026, 10, 9, 18, minute)),
      'readBy': <String>[],
    });
  }

  setUp(() async {
    db = FakeFirebaseFirestore();
    await saveUser('me', 'Vishnu');
    await saveUser('aanya', 'Aanya');
    await saveUser('kavya', 'Kavya');
  });

  final overrides = [
    currentUidProvider.overrideWithValue('me'),
    currentUserProfileProvider.overrideWithValue(const AsyncData(me)),
  ];

  Widget wrap(Widget screen) {
    return ProviderScope(
      overrides: [firestoreProvider.overrideWithValue(db), ...overrides],
      child: MaterialApp(theme: PairUpTheme.light(), home: screen),
    );
  }

  group('TimeFormat', () {
    final now = DateTime(2026, 10, 9, 20);

    test('formats the clock in 12-hour time', () {
      expect(TimeFormat.clock(DateTime(2026, 10, 9, 18, 24)), '6:24 PM');
      expect(TimeFormat.clock(DateTime(2026, 10, 9, 0, 5)), '12:05 AM');
      expect(TimeFormat.clock(DateTime(2026, 10, 9, 12)), '12:00 PM');
    });

    test('names the day relative to today', () {
      expect(TimeFormat.day(DateTime(2026, 10, 9, 1), now: now), Strings.today);
      expect(TimeFormat.day(DateTime(2026, 10, 8, 23), now: now), Strings.yesterday);
      expect(TimeFormat.day(DateTime(2026, 10, 5), now: now), 'Mon');
      expect(TimeFormat.day(DateTime(2026, 9, 1), now: now), '1 Sep');
      expect(TimeFormat.day(DateTime(2025, 9, 1), now: now), '1 Sep 2025');
    });

    test('the list shows a clock today and a day otherwise', () {
      expect(TimeFormat.listTime(DateTime(2026, 10, 9, 18, 24), now: now), '6:24 PM');
      expect(TimeFormat.listTime(DateTime(2026, 10, 8, 18, 24), now: now), Strings.yesterday);
    });
  });

  group('NewMatchWatcher', () {
    test('ignores matches that exist at startup and announces later ones', () async {
      await saveMatch('aanya');
      final container = ProviderContainer(
        overrides: [firestoreProvider.overrideWithValue(db), ...overrides],
      );
      addTearDown(container.dispose);

      final seen = <String?>[];
      container.listen(newMatchProvider, (_, next) => seen.add(next), fireImmediately: true);
      await container.read(matchesProvider.future);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(newMatchProvider), isNull);

      await saveMatch('kavya');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(container.read(newMatchProvider), 'kavya_me');

      container.read(newMatchProvider.notifier).markShown('kavya_me');
      expect(container.read(newMatchProvider), isNull);
    });

    test('adds up unread messages across matches', () async {
      await saveMatch('aanya', lastMessage: 'Hi', unread: 2);
      await saveMatch('kavya', lastMessage: 'Hey', unread: 3);
      final container = ProviderContainer(
        overrides: [firestoreProvider.overrideWithValue(db), ...overrides],
      );
      addTearDown(container.dispose);

      // Riverpod pauses a stream nobody listens to, so keep it active.
      container.listen(unreadCountProvider, (_, _) {});
      await container.read(matchesProvider.future);
      expect(container.read(unreadCountProvider), 5);
    });
  });

  group('MatchesScreen', () {
    testWidgets('shows an empty state without matches', (tester) async {
      await tester.pumpWidget(wrap(const MatchesScreen()));
      await tester.pumpAndSettle();

      expect(find.text(Strings.matchesEmptyTitle), findsOneWidget);
    });

    testWidgets('separates new matches from conversations', (tester) async {
      await saveMatch('aanya', lastMessage: 'Coffee to swap tips?', unread: 2);
      await saveMatch('kavya');
      await tester.pumpWidget(wrap(const MatchesScreen()));
      await tester.pumpAndSettle();

      expect(find.text(Strings.newMatches.toUpperCase()), findsOneWidget);
      expect(find.text(Strings.messages.toUpperCase()), findsOneWidget);
      expect(find.text('Kavya'), findsOneWidget);
      expect(find.text('Aanya'), findsOneWidget);
      expect(find.text('Coffee to swap tips?'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });

    testWidgets('hides matches that were ended', (tester) async {
      await saveMatch('aanya', lastMessage: 'Bye', isActive: false);
      await tester.pumpWidget(wrap(const MatchesScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Aanya'), findsNothing);
      expect(find.text(Strings.matchesEmptyTitle), findsOneWidget);
    });
  });

  testWidgets('MatchScreen names the other person and offers both actions', (tester) async {
    await saveMatch('aanya');
    await tester.pumpWidget(wrap(const MatchScreen(matchId: 'aanya_me')));
    await tester.pumpAndSettle();

    expect(find.text(Strings.matchTitle), findsOneWidget);
    expect(find.text(Strings.matchSubtitle('Aanya')), findsOneWidget);
    expect(find.text(Strings.sendMessage), findsOneWidget);
    expect(find.text(Strings.keepSwiping), findsOneWidget);
  });

  group('ChatScreen', () {
    const matchId = 'aanya_me';

    testWidgets('shows the conversation with the matched header', (tester) async {
      await saveMatch('aanya', lastMessage: 'Thanks!');
      await saveMessage(matchId, 'm1', 'aanya', 'Hi! Loved your travel pics', 13);
      await saveMessage(matchId, 'm2', 'me', 'Thanks! Ladakh last summer.', 14);
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      expect(find.text('Aanya'), findsOneWidget);
      expect(find.text('Hi! Loved your travel pics'), findsOneWidget);
      expect(find.text('Thanks! Ladakh last summer.'), findsOneWidget);
      expect(find.textContaining('Matched'), findsOneWidget);
    });

    testWidgets('sending a message writes it and clears the input', (tester) async {
      await saveMatch('aanya');
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '  Coffee to swap tips?  ');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(Strings.send));
      await tester.pumpAndSettle();

      final messages = (await db.collection('matches/$matchId/messages').get()).docs;
      expect(messages.single.data()['text'], 'Coffee to swap tips?');
      expect(messages.single.data()['senderId'], 'me');
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
      expect(find.text('Coffee to swap tips?'), findsOneWidget);
    });

    testWidgets('opening the chat marks received messages read and clears the badge', (
      tester,
    ) async {
      await saveMatch('aanya', lastMessage: 'Hi', unread: 1);
      await saveMessage(matchId, 'm1', 'aanya', 'Hi', 13);
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      expect((await db.doc('matches/$matchId/messages/m1').get()).data()!['readBy'], ['me']);
      expect((await db.doc('matches/$matchId').get()).data()!['unread']['me'], 0);
    });

    testWidgets('shows Seen under my last message once it is read', (tester) async {
      await saveMatch('aanya', lastMessage: 'Hello');
      await saveMessage(matchId, 'm1', 'me', 'Hello', 13);
      await db.doc('matches/$matchId/messages/m1').update({
        'readBy': ['aanya'],
      });
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      expect(find.text(Strings.seen), findsOneWidget);
    });

    testWidgets('shows who is typing', (tester) async {
      await saveMatch('aanya');
      await db.doc('matches/$matchId').update({'typing.aanya': Timestamp.now()});
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      expect(find.text(Strings.isTyping('Aanya')), findsOneWidget);
    });

    testWidgets('an ended match cannot be written to', (tester) async {
      await saveMatch('aanya', lastMessage: 'Bye', isActive: false);
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      expect(find.text(Strings.conversationEnded), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('unmatching from the menu ends the match after confirmation', (tester) async {
      await saveMatch('aanya', lastMessage: 'Hi');
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(Strings.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.unmatch));
      await tester.pumpAndSettle();
      expect(find.text(Strings.unmatchTitle('Aanya')), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, Strings.unmatch));
      await tester.pumpAndSettle();

      expect((await db.doc('matches/$matchId').get()).data()!['isActive'], isFalse);
    });
  });


  group('deleting', () {
    const matchId = 'aanya_me';

    testWidgets('long-pressing my message offers both options; for everyone clears it', (
      tester,
    ) async {
      await saveMatch('aanya', lastMessage: 'Oops');
      await saveMessage(matchId, 'm1', 'me', 'Oops', 13);
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Oops'));
      await tester.pumpAndSettle();
      expect(find.text(Strings.deleteForMe), findsOneWidget);
      expect(find.text(Strings.deleteForEveryone), findsOneWidget);

      await tester.tap(find.text(Strings.deleteForEveryone));
      await tester.pumpAndSettle();
      expect(find.text(Strings.deleteForEveryoneTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, Strings.delete));
      await tester.pumpAndSettle();

      final saved = (await db.doc('matches/$matchId/messages/m1').get()).data()!;
      expect(saved['deletedForEveryone'], isTrue);
      expect(saved['text'], isEmpty);
      expect(find.text(Strings.messageDeleted), findsOneWidget);
      expect(find.text('Oops'), findsNothing);
    });

    testWidgets('a received message can only be deleted for me, and then disappears', (
      tester,
    ) async {
      await saveMatch('aanya', lastMessage: 'Hi');
      await saveMessage(matchId, 'm1', 'aanya', 'Hi there', 13);
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      await tester.longPress(find.text('Hi there'));
      await tester.pumpAndSettle();
      expect(find.text(Strings.deleteForEveryone), findsNothing);

      await tester.tap(find.text(Strings.deleteForMe));
      await tester.pumpAndSettle();

      expect(
        (await db.doc('matches/$matchId/messages/m1').get()).data()!['deletedFor'],
        ['me'],
      );
      expect(find.text('Hi there'), findsNothing);
    });

    testWidgets('a message deleted for everyone shows as deleted to the other person', (
      tester,
    ) async {
      await saveMatch('aanya', lastMessage: 'This message was deleted');
      await saveMessage(matchId, 'm1', 'aanya', '', 13);
      await db.doc('matches/$matchId/messages/m1').update({'deletedForEveryone': true});
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      expect(find.text(Strings.messageDeleted), findsOneWidget);
    });

    testWidgets('Delete chat clears the conversation for me after confirmation', (tester) async {
      await saveMatch('aanya', lastMessage: 'Hi', unread: 1);
      await saveMessage(matchId, 'm1', 'aanya', 'Hi there', 13);
      await tester.pumpWidget(wrap(const ChatScreen(matchId: matchId)));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(Strings.more));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.deleteChat));
      await tester.pumpAndSettle();
      expect(find.text(Strings.deleteChatTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, Strings.delete));
      await tester.pumpAndSettle();

      final match = (await db.doc('matches/$matchId').get()).data()!;
      expect((match['clearedAt'] as Map).keys, ['me']);
      expect(match['isActive'], isTrue);
      expect(find.text('Hi there'), findsNothing);
    });

    testWidgets('the Matches list hides a deleted chat until a newer message', (tester) async {
      await saveMatch('aanya', lastMessage: 'Old news', lastMessageAt: DateTime(2026, 10, 9, 10));
      await db.doc('matches/$matchId').update({
        'clearedAt': {'me': Timestamp.fromDate(DateTime(2026, 10, 9, 11))},
      });
      await tester.pumpWidget(wrap(const MatchesScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Old news'), findsNothing);

      await db.doc('matches/$matchId').update({
        'lastMessage': 'Are you there?',
        'lastMessageAt': Timestamp.fromDate(DateTime(2026, 10, 9, 12)),
      });
      await tester.pumpAndSettle();
      expect(find.text('Are you there?'), findsOneWidget);
    });
  });
}
