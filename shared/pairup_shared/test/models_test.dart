import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  late FakeFirebaseFirestore db;
  final created = DateTime(2026, 10, 9, 18, 24);

  setUp(() => db = FakeFirebaseFirestore());

  /// Writes [data] to [path] and reads the document back.
  Future<DocumentSnapshot<Map<String, dynamic>>> roundTrip(
    String path,
    Map<String, dynamic> data,
  ) async {
    await db.doc(path).set(data);
    return db.doc(path).get();
  }

  group('matchIdFor', () {
    test('sorts the uids and joins them with an underscore', () {
      expect(matchIdFor('bob', 'alice'), 'alice_bob');
      expect(matchIdFor('alice', 'bob'), 'alice_bob');
    });

    test('is the same whichever user comes first', () {
      expect(matchIdFor('uidZ', 'uidA'), matchIdFor('uidA', 'uidZ'));
    });

    test('blockIdFor keeps the direction', () {
      expect(blockIdFor(blockerId: 'a', blockedId: 'b'), 'a_b');
      expect(blockIdFor(blockerId: 'b', blockedId: 'a'), 'b_a');
    });
  });

  group('AppUser', () {
    final user = AppUser(
      id: 'uid1',
      name: 'Aanya',
      age: 26,
      gender: Gender.woman,
      interestedIn: const [Gender.man, Gender.other],
      bio: 'UX designer who loves the mountains',
      interests: const ['Coffee', 'Travel', 'Music'],
      photos: const ['https://example.com/1.jpg', 'https://example.com/2.jpg'],
      job: 'UX Designer',
      city: 'Jaipur',
      geohash: 'tsqdx',
      geopoint: const GeoPoint(26.9124, 75.7873),
      ageRange: const AgeRange(min: 24, max: 32),
      maxDistanceKm: 25,
      profileComplete: true,
      isVerified: true,
      lastActive: created,
      createdAt: created,
    );

    test('survives a Firestore round trip', () async {
      final doc = await roundTrip('users/uid1', user.toFirestore());
      expect(AppUser.fromDoc(doc), user);
    });

    test('does not store the id inside the document', () {
      expect(user.toFirestore().containsKey('id'), isFalse);
    });

    test('writes enums as names and nested models as maps', () {
      final json = user.toFirestore();
      expect(json['gender'], 'woman');
      expect(json['interestedIn'], ['man', 'other']);
      expect(json['ageRange'], {'min': 24, 'max': 32});
      expect(json['createdAt'], isA<Timestamp>());
      expect(json['geopoint'], isA<GeoPoint>());
    });

    test('falls back to defaults for a nearly empty document', () async {
      final doc = await roundTrip('users/uid2', {'name': 'Riya'});
      final parsed = AppUser.fromDoc(doc);

      expect(parsed.id, 'uid2');
      expect(parsed.photos, isEmpty);
      expect(parsed.primaryPhoto, isNull);
      expect(parsed.ageRange, const AgeRange());
      expect(parsed.maxDistanceKm, 50);
      expect(parsed.profileComplete, isFalse);
      expect(parsed.isActive, isTrue);
      expect(parsed.isBanned, isFalse);
      expect(parsed.createdAt, isNull);
    });

    test('primaryPhoto is the first photo', () {
      expect(user.primaryPhoto, 'https://example.com/1.jpg');
    });
  });

  test('PrivateProfile survives a Firestore round trip', () async {
    final profile = PrivateProfile(
      phone: '+910000000000',
      dob: DateTime(1999, 5, 14),
      exactLocation: const GeoPoint(26.9, 75.8),
      fcmTokens: const ['token-a'],
      likesToday: 12,
      likesResetAt: created,
    );

    final doc = await roundTrip('users/uid1/private/data', profile.toJson());
    expect(PrivateProfile.fromJson(doc.data()!), profile);
  });

  group('Swipe', () {
    test('survives a Firestore round trip with the target as document id', () async {
      final swipe = Swipe(
        targetUid: 'uid2',
        direction: SwipeDirection.superlike,
        createdAt: created,
      );

      final doc = await roundTrip('users/uid1/swipes/uid2', swipe.toFirestore());
      expect(doc.data()!.containsKey('targetUid'), isFalse);
      expect(doc.data()!['direction'], 'superlike');
      expect(Swipe.fromDoc(doc), swipe);
    });

    test('only like and superlike are positive', () {
      expect(SwipeDirection.like.isPositive, isTrue);
      expect(SwipeDirection.superlike.isPositive, isTrue);
      expect(SwipeDirection.pass.isPositive, isFalse);
    });
  });

  group('Match', () {
    final match = Match(
      id: 'alice_bob',
      users: const ['alice', 'bob'],
      createdAt: created,
      lastMessage: 'Coffee to swap tips?',
      lastMessageAt: created,
      unread: const {'alice': 2, 'bob': 0},
      typing: {'bob': created},
    );

    test('survives a Firestore round trip', () async {
      final doc = await roundTrip('matches/alice_bob', match.toJson()..remove('id'));
      expect(Match.fromDoc(doc), match);
    });

    test('finds the other user and the unread count', () {
      expect(match.otherUid('alice'), 'bob');
      expect(match.otherUid('bob'), 'alice');
      expect(match.unreadFor('alice'), 2);
      expect(match.unreadFor('nobody'), 0);
    });

    test('is new until the first message', () {
      expect(match.isNew, isFalse);
      expect(const Match(id: 'a_b', users: ['a', 'b']).isNew, isTrue);
    });

    test('typing expires after five seconds', () {
      expect(match.isTyping('bob', now: created.add(const Duration(seconds: 4))), isTrue);
      expect(match.isTyping('bob', now: created.add(const Duration(seconds: 6))), isFalse);
      expect(match.isTyping('alice', now: created), isFalse);
    });
  });

  test('Message survives a Firestore round trip', () async {
    final message = Message(
      id: 'm1',
      senderId: 'alice',
      text: 'Hi! Loved your travel pics',
      createdAt: created,
      readBy: const ['bob'],
    );

    final doc = await roundTrip('matches/alice_bob/messages/m1', message.toFirestore());
    final parsed = Message.fromDoc(doc);
    expect(parsed, message);
    expect(parsed.isReadBy('bob'), isTrue);
    expect(parsed.isReadBy('alice'), isFalse);
  });

  group('Report', () {
    test('survives a Firestore round trip', () async {
      final report = Report(
        id: 'r1',
        reporterId: 'alice',
        reportedId: 'bob',
        reason: ReportReason.fakeProfile,
        details: 'Photos appear taken from a public website.',
        matchId: 'alice_bob',
        status: ReportStatus.inReview,
        action: ReportAction.warn,
        handledBy: 'mod1',
        createdAt: created,
      );

      final doc = await roundTrip('reports/r1', report.toFirestore());
      expect(doc.data()!['status'], 'inReview');
      expect(doc.data()!['reason'], 'fakeProfile');
      expect(Report.fromDoc(doc), report);
    });

    test('a new report is open with no action', () {
      const report = Report(reporterId: 'a', reportedId: 'b', reason: ReportReason.spam);
      expect(report.status, ReportStatus.open);
      expect(report.action, isNull);
      expect(report.handledBy, isNull);
    });
  });

  test('Block survives a Firestore round trip', () async {
    final block = Block(blockerId: 'alice', blockedId: 'bob', createdAt: created);

    final doc = await roundTrip('blocks/alice_bob', block.toJson());
    expect(Block.fromJson(doc.data()!), block);
  });

  group('AdminSettings', () {
    test('survives a Firestore round trip', () async {
      const settings = AdminSettings(
        dailyLikeLimit: 80,
        minAge: 21,
        bannedWords: ['spam'],
        minAppVersion: '1.2.0',
      );

      final doc = await roundTrip('adminSettings/app', settings.toJson());
      expect(AdminSettings.fromJson(doc.data()!), settings);
    });

    test('defaults to 50 likes a day and a minimum age of 18', () {
      final settings = AdminSettings.fromJson(const {});
      expect(settings.dailyLikeLimit, 50);
      expect(settings.minAge, 18);
      expect(settings.minAppVersion, isEmpty);
    });
  });

  group('DailyStats', () {
    test('reads the day from the document id', () async {
      final doc = await roundTrip('stats/daily_2026-10-09', {
        'signups': 31,
        'activeUsers': 3912,
        'matches': 1206,
        'reports': 8,
      });
      final stats = DailyStats.fromDoc(doc);

      expect(stats.date, '2026-10-09');
      expect(stats.day, DateTime(2026, 10, 9));
      expect(stats.signups, 31);
      expect(stats.activeUsers, 3912);
    });

    test('builds a zero-padded document id', () {
      expect(DailyStats.docIdFor(DateTime(2026, 1, 5)), 'daily_2026-01-05');
    });
  });

  group('TimestampConverter', () {
    const converter = TimestampConverter();

    test('accepts a Timestamp, epoch milliseconds and an ISO string', () {
      expect(converter.fromJson(Timestamp.fromDate(created)), created);
      expect(converter.fromJson(created.millisecondsSinceEpoch), created);
      expect(converter.fromJson(created.toIso8601String()), created);
    });

    test('rejects anything else', () {
      expect(() => converter.fromJson(true), throwsArgumentError);
    });
  });


  group('message and chat deletion', () {
    final cleared = DateTime(2026, 10, 10, 12);

    test('a message deleted for me is hidden only for me', () {
      const message = Message(id: 'm1', senderId: 'alice', deletedFor: ['bob']);
      expect(message.isVisibleTo('bob'), isFalse);
      expect(message.isVisibleTo('alice'), isTrue);
    });

    test('only the sender can delete for everyone, once', () {
      const message = Message(id: 'm1', senderId: 'alice');
      expect(message.canDeleteForEveryone('alice'), isTrue);
      expect(message.canDeleteForEveryone('bob'), isFalse);
      expect(message.copyWith(deletedForEveryone: true).canDeleteForEveryone('alice'), isFalse);
    });

    test('a deleted chat stays hidden until a newer message arrives', () {
      final match = Match(
        id: 'alice_bob',
        users: const ['alice', 'bob'],
        lastMessage: 'old',
        lastMessageAt: cleared.subtract(const Duration(minutes: 1)),
        clearedAt: {'alice': cleared},
      );
      expect(match.isHiddenFor('alice'), isTrue);
      expect(match.isHiddenFor('bob'), isFalse);
      expect(
        match.copyWith(lastMessageAt: cleared.add(const Duration(minutes: 1))).isHiddenFor('alice'),
        isFalse,
      );
    });

    test('only messages after the clear are shown to the person who deleted the chat', () {
      final match = Match(id: 'alice_bob', clearedAt: {'alice': cleared});
      final before = Message(senderId: 'bob', createdAt: cleared.subtract(const Duration(hours: 1)));
      final after = Message(senderId: 'bob', createdAt: cleared.add(const Duration(seconds: 1)));
      const pending = Message(senderId: 'alice');

      expect(match.isAfterClearFor('alice', before), isFalse);
      expect(match.isAfterClearFor('alice', after), isTrue);
      expect(match.isAfterClearFor('alice', pending), isTrue);
      expect(match.isAfterClearFor('bob', before), isTrue);
    });

    test('the deletion fields survive a Firestore round trip', () async {
      final message = Message(
        id: 'm1',
        senderId: 'alice',
        createdAt: created,
        deletedFor: const ['bob'],
        deletedForEveryone: true,
      );
      final doc = await roundTrip('matches/a_b/messages/m1', message.toFirestore());
      expect(Message.fromDoc(doc), message);

      final match = Match(id: 'a_b', users: const ['a', 'b'], clearedAt: {'a': created});
      final matchDoc = await roundTrip('matches/a_b', match.toJson()..remove('id'));
      expect(Match.fromDoc(matchDoc).clearedAt, {'a': created});
    });
  });
}
