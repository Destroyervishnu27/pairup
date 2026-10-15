import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  late FakeFirebaseFirestore db;

  setUp(() => db = FakeFirebaseFirestore());

  group('UserRepository', () {
    late UserRepository users;

    setUp(() => users = UserRepository(db));

    Future<void> onboard({String name = ' Aanya '}) {
      return users.saveOnboardingProfile(
        uid: 'u1',
        name: name,
        dob: DateTime(1999, 5, 14),
        gender: Gender.woman,
        interestedIn: const [Gender.man],
        photos: const ['a.jpg', 'b.jpg'],
        bio: ' Hello ',
        interests: const ['Coffee', 'Travel', 'Music'],
        phone: '+910000000000',
      );
    }

    test('ageFromDob counts whole years and respects the birthday', () {
      final dob = DateTime(2000, 10, 10);
      expect(UserRepository.ageFromDob(dob, today: DateTime(2026, 10, 9)), 25);
      expect(UserRepository.ageFromDob(dob, today: DateTime(2026, 10, 10)), 26);
      expect(UserRepository.ageFromDob(dob, today: DateTime(2018, 10, 9)), 17);
    });

    test('onboarding writes the public profile without sensitive fields', () async {
      await onboard();
      final user = (await users.getUser('u1'))!;

      expect(user.name, 'Aanya');
      expect(user.bio, 'Hello');
      expect(user.gender, Gender.woman);
      expect(user.interestedIn, [Gender.man]);
      expect(user.photos, ['a.jpg', 'b.jpg']);
      expect(user.age, UserRepository.ageFromDob(DateTime(1999, 5, 14)));
      expect(user.profileComplete, isFalse);
      expect(user.isActive, isTrue);

      final public = (await db.doc('users/u1').get()).data()!;
      expect(public.containsKey('dob'), isFalse);
      expect(public.containsKey('phone'), isFalse);
      expect(public.containsKey('isBanned'), isFalse);
      expect(public.containsKey('isVerified'), isFalse);
    });

    test('onboarding puts the DOB and phone in the private document', () async {
      await onboard();
      final private = (await users.getPrivate('u1'))!;

      expect(private.dob, DateTime(1999, 5, 14));
      expect(private.phone, '+910000000000');
    });

    test('saving onboarding again keeps discovery settings and completion', () async {
      await onboard();
      await users.completeProfile('u1');
      await users.updateDiscoverySettings('u1', maxDistanceKm: 10);
      await onboard(name: 'Aanya S');

      final user = (await users.getUser('u1'))!;
      expect(user.name, 'Aanya S');
      expect(user.profileComplete, isTrue);
      expect(user.maxDistanceKm, 10);
    });

    test('updateProfile changes only the fields passed', () async {
      await onboard();
      await users.updateProfile('u1', bio: 'New bio', job: 'UX Designer');

      final user = (await users.getUser('u1'))!;
      expect(user.bio, 'New bio');
      expect(user.job, 'UX Designer');
      expect(user.name, 'Aanya');
      expect(user.photos, ['a.jpg', 'b.jpg']);
    });

    test('updateLocation splits approximate and exact positions', () async {
      await onboard();
      await users.updateLocation(
        'u1',
        geohash: 'tsqdx',
        approximate: const GeoPoint(26.91, 75.79),
        exact: const GeoPoint(26.9124, 75.7873),
      );

      expect((await users.getUser('u1'))!.geopoint, const GeoPoint(26.91, 75.79));
      expect((await users.getPrivate('u1'))!.exactLocation, const GeoPoint(26.9124, 75.7873));
      expect((await db.doc('users/u1').get()).data()!.containsKey('exactLocation'), isFalse);
    });

    test('FCM tokens are added once and removed', () async {
      await users.addFcmToken('u1', 't1');
      await users.addFcmToken('u1', 't1');
      await users.addFcmToken('u1', 't2');
      expect((await users.getPrivate('u1'))!.fcmTokens, ['t1', 't2']);

      await users.removeFcmToken('u1', 't1');
      expect((await users.getPrivate('u1'))!.fcmTokens, ['t2']);
    });

    test('watchUser emits null before the profile exists', () async {
      expect(await users.watchUser('nobody').first, isNull);
      expect(await users.getUsers(['nobody']), isEmpty);
    });
  });

  group('SwipeRepository', () {
    test('stores a swipe under the swiper keyed by the target', () async {
      final swipes = SwipeRepository(db);
      await swipes.swipe(uid: 'u1', targetUid: 'u2', direction: SwipeDirection.like);
      await swipes.swipe(uid: 'u1', targetUid: 'u3', direction: SwipeDirection.pass);

      expect(await swipes.swipedUids('u1'), {'u2', 'u3'});
      expect(await swipes.swipedUids('u2'), isEmpty);
      final swipe = await swipes.getSwipe(uid: 'u1', targetUid: 'u2');
      expect(swipe!.direction, SwipeDirection.like);
      expect(swipe.createdAt, isNotNull);
    });
  });

  group('MatchRepository', () {
    late MatchRepository matches;

    setUp(() async {
      matches = MatchRepository(db);
      await db.doc('matches/a_b').set({
        'users': ['a', 'b'],
        'isActive': true,
        'lastMessageAt': Timestamp.fromDate(DateTime(2026, 10, 1)),
        'unread': {'a': 3, 'b': 0},
      });
      await db.doc('matches/a_c').set({
        'users': ['a', 'c'],
        'isActive': true,
        'lastMessageAt': Timestamp.fromDate(DateTime(2026, 10, 5)),
      });
      await db.doc('matches/a_d').set({
        'users': ['a', 'd'],
        'isActive': false,
        'lastMessageAt': Timestamp.fromDate(DateTime(2026, 10, 9)),
      });
    });

    test('lists active matches, most recent first', () async {
      final list = await matches.watchMatches('a').first;
      expect([for (final m in list) m.id], ['a_c', 'a_b']);
      expect((await matches.watchMatches('b').first).single.id, 'a_b');
    });

    test('matchedUids includes unmatched people so they are not shown again', () async {
      expect(await matches.matchedUids('a'), {'b', 'c', 'd'});
    });

    test('markRead clears only my unread count', () async {
      await matches.markRead(matchId: 'a_b', uid: 'a');
      final match = (await matches.getMatch('a_b'))!;
      expect(match.unreadFor('a'), 0);
      expect(match.unreadFor('b'), 0);
    });

    test('setTyping records and clears the typing time', () async {
      await matches.setTyping(matchId: 'a_b', uid: 'a');
      expect((await matches.getMatch('a_b'))!.typing.containsKey('a'), isTrue);

      await matches.setTyping(matchId: 'a_b', uid: 'a', isTyping: false);
      expect((await matches.getMatch('a_b'))!.typing.containsKey('a'), isFalse);
    });

    test('unmatch hides the match from the list', () async {
      await matches.unmatch('a_b');
      expect([for (final m in await matches.watchMatches('a').first) m.id], ['a_c']);
    });
  });

  group('ChatRepository', () {
    late ChatRepository chat;

    setUp(() => chat = ChatRepository(db));

    test('sends trimmed text and ignores empty messages', () async {
      await chat.sendMessage(matchId: 'a_b', senderId: 'a', text: '  Hi there  ');
      await chat.sendMessage(matchId: 'a_b', senderId: 'a', text: '   ');

      final messages = await chat.watchMessages('a_b').first;
      expect(messages, hasLength(1));
      expect(messages.single.text, 'Hi there');
      expect(messages.single.senderId, 'a');
      expect(messages.single.readBy, isEmpty);
    });

    test('cuts text longer than the limit', () async {
      await chat.sendMessage(matchId: 'a_b', senderId: 'a', text: 'x' * (Message.maxLength + 50));
      expect((await chat.watchMessages('a_b').first).single.text.length, Message.maxLength);
    });

    test('marks only the other person\'s messages as read', () async {
      await chat.sendMessage(matchId: 'a_b', senderId: 'a', text: 'from a');
      await chat.sendMessage(matchId: 'a_b', senderId: 'b', text: 'from b');
      final before = await chat.watchMessages('a_b').first;

      await chat.markMessagesRead(matchId: 'a_b', uid: 'a', messages: before);

      final after = await chat.watchMessages('a_b').first;
      expect(after.firstWhere((m) => m.senderId == 'b').readBy, ['a']);
      expect(after.firstWhere((m) => m.senderId == 'a').readBy, isEmpty);
    });

    test('limits the page size', () async {
      for (var i = 0; i < 5; i++) {
        await chat.sendMessage(matchId: 'a_b', senderId: 'a', text: 'm$i');
      }
      expect(await chat.watchMessages('a_b', limit: 3).first, hasLength(3));
    });
  });

  group('ReportRepository', () {
    test('creates an open report and moves it through the queue', () async {
      final reports = ReportRepository(db);
      await reports.createReport(
        reporterId: 'a',
        reportedId: 'b',
        reason: ReportReason.harassment,
        details: ' abusive messages ',
        matchId: 'a_b',
      );

      final open = await reports.watchReports(ReportStatus.open).first;
      expect(open.single.details, 'abusive messages');
      expect(open.single.matchId, 'a_b');
      expect(open.single.action, isNull);

      await reports.updateReport(
        open.single.id,
        status: ReportStatus.closed,
        handledBy: 'mod1',
        action: ReportAction.ban,
      );

      expect(await reports.watchReports(ReportStatus.open).first, isEmpty);
      final closed = (await reports.watchReports(ReportStatus.closed).first).single;
      expect(closed.handledBy, 'mod1');
      expect(closed.action, ReportAction.ban);
    });
  });

  group('BlockRepository', () {
    test('a block hides both users from each other', () async {
      final blocks = BlockRepository(db);
      await blocks.block(blockerId: 'a', blockedId: 'b');
      await blocks.block(blockerId: 'c', blockedId: 'a');

      expect(await blocks.hiddenUids('a'), {'b', 'c'});
      expect(await blocks.hiddenUids('b'), {'a'});
      expect(await blocks.watchBlockedByMe('a').first, {'b'});

      await blocks.unblock(blockerId: 'a', blockedId: 'b');
      expect(await blocks.hiddenUids('b'), isEmpty);
    });
  });

  test('AdminRole reads the role claim', () {
    expect(AdminRole.fromClaim('superAdmin'), AdminRole.superAdmin);
    expect(AdminRole.fromClaim('moderator')!.canModerate, isTrue);
    expect(AdminRole.fromClaim('viewer')!.canModerate, isFalse);
    expect(AdminRole.fromClaim('hacker'), isNull);
    expect(AdminRole.fromClaim(null), isNull);
  });


  group('deleting messages and chats', () {
    late ChatRepository chat;
    late MatchRepository matches;

    setUp(() async {
      chat = ChatRepository(db);
      matches = MatchRepository(db);
      await db.doc('matches/a_b').set({
        'users': ['a', 'b'],
        'isActive': true,
        'unread': {'a': 2, 'b': 0},
      });
      await db.doc('matches/a_b/messages/m1').set({'senderId': 'a', 'text': 'Hello', 'readBy': []});
    });

    test('delete for me adds only my uid', () async {
      await chat.deleteForMe(matchId: 'a_b', messageId: 'm1', uid: 'b');
      final message = (await chat.watchMessages('a_b').first).single;
      expect(message.deletedFor, ['b']);
      expect(message.text, 'Hello');
    });

    test('delete for everyone clears the text', () async {
      await chat.deleteForEveryone(matchId: 'a_b', messageId: 'm1');
      final message = (await chat.watchMessages('a_b').first).single;
      expect(message.deletedForEveryone, isTrue);
      expect(message.text, isEmpty);
    });

    test('deleting a chat stamps my clear time and my unread count only', () async {
      await matches.clearChat(matchId: 'a_b', uid: 'a');
      final match = (await matches.getMatch('a_b'))!;
      expect(match.clearedAt.keys, ['a']);
      expect(match.unreadFor('a'), 0);
      expect(match.isActive, isTrue, reason: 'deleting a chat is not an unmatch');
    });
  });
}
