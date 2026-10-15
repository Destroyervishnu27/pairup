import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_app/app/strings.dart';
import 'package:pairup_app/features/discover/application/discover_controller.dart';
import 'package:pairup_app/features/discover/presentation/discover_screen.dart';
import 'package:pairup_app/features/settings/presentation/discovery_settings_screen.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  late FakeFirebaseFirestore db;

  AppUser person(String id, {Gender gender = Gender.man, int age = 28}) {
    final location = UserLocation.from(latitude: 26.91, longitude: 75.79);
    return AppUser(
      id: id,
      name: id,
      age: age,
      gender: gender,
      interestedIn: gender == Gender.man ? const [Gender.woman] : const [Gender.man],
      photos: const [],
      interests: const ['Coffee', 'Travel', 'Music'],
      job: 'Designer',
      geopoint: location.approximate,
      geohash: location.geohash,
      profileComplete: true,
    );
  }

  final viewer = person('viewer', gender: Gender.woman);

  Future<void> save(AppUser user) => db.doc('users/${user.id}').set(user.toFirestore());

  setUp(() async {
    db = FakeFirebaseFirestore();
    await save(viewer);
  });

  List<Override> overrides({PrivateProfile? private, int likeLimit = 50, AppUser? profile}) => [
    firestoreProvider.overrideWithValue(db),
    currentUidProvider.overrideWithValue('viewer'),
    currentUserProfileProvider.overrideWithValue(AsyncData(profile ?? viewer)),
    currentPrivateProfileProvider.overrideWithValue(AsyncData(private)),
    appSettingsProvider.overrideWithValue(AsyncData(AdminSettings(dailyLikeLimit: likeLimit))),
  ];

  ProviderContainer container({PrivateProfile? private, int likeLimit = 50}) {
    final container = ProviderContainer(
      overrides: overrides(private: private, likeLimit: likeLimit),
    );
    addTearDown(container.dispose);
    return container;
  }

  /// Starts the controller and waits for the first deck.
  Future<DiscoverController> start(ProviderContainer c) async {
    final controller = c.read(discoverControllerProvider.notifier);
    await controller.reload();
    return controller;
  }

  group('DiscoverController', () {
    test('deals people nearby and leaves out swiped, matched and blocked ones', () async {
      for (final id in ['bob', 'swiped', 'matched', 'blocked', 'blocker']) {
        await save(person(id));
      }
      await db.doc('users/viewer/swipes/swiped').set({'direction': 'pass'});
      await db.doc('matches/matched_viewer').set({
        'users': ['matched', 'viewer'],
        'isActive': true,
      });
      await db.doc('blocks/viewer_blocked').set({'blockerId': 'viewer', 'blockedId': 'blocked'});
      await db.doc('blocks/blocker_viewer').set({'blockerId': 'blocker', 'blockedId': 'viewer'});

      final c = container();
      await start(c);

      final state = c.read(discoverControllerProvider);
      expect(state.status, DiscoverStatus.ready);
      expect([for (final card in state.cards) card.user.id], ['bob']);
    });

    test('only filters and location change the search key', () {
      final key = DiscoverController.searchKey(viewer);

      expect(
        DiscoverController.searchKey(
          viewer.copyWith(bio: 'New bio', lastActive: DateTime(2026, 10, 9), photos: ['x.jpg']),
        ),
        key,
        reason: 'edits that do not affect discovery must not restart the deck',
      );
      // A fresh but equal list is still the same search.
      expect(
        DiscoverController.searchKey(viewer.copyWith(interestedIn: [...viewer.interestedIn])),
        key,
      );

      expect(DiscoverController.searchKey(viewer.copyWith(maxDistanceKm: 10)), isNot(key));
      expect(
        DiscoverController.searchKey(viewer.copyWith(ageRange: const AgeRange(min: 21, max: 30))),
        isNot(key),
      );
      expect(
        DiscoverController.searchKey(viewer.copyWith(interestedIn: const [Gender.woman])),
        isNot(key),
      );
      expect(DiscoverController.searchKey(viewer.copyWith(geohash: 'other')), isNot(key));
      expect(DiscoverController.searchKey(null), isNull);
    });

    test('is empty when nobody matches the filters', () async {
      await save(person('otherWoman', gender: Gender.woman));
      final c = container();
      await start(c);

      expect(c.read(discoverControllerProvider).status, DiscoverStatus.empty);
    });

    test('a swipe is written under the viewer, keyed by the target', () async {
      await save(person('bob'));
      final c = container();
      final controller = await start(c);

      expect(controller.swipe(0, SwipeDirection.superlike), isTrue);
      await Future<void>.delayed(Duration.zero);

      final swipe = await db.doc('users/viewer/swipes/bob').get();
      expect(swipe.data()!['direction'], 'superlike');
    });

    test('likes are refused at the daily limit but passes still work', () async {
      await save(person('bob'));
      await save(person('carl'));
      final c = container(
        likeLimit: 50,
        private: PrivateProfile(likesToday: 50, likesResetAt: DateTime.now()),
      );
      final controller = await start(c);

      expect(controller.isLikeLimitReached, isTrue);
      expect(controller.swipe(0, SwipeDirection.like), isFalse);
      expect(controller.swipe(0, SwipeDirection.superlike), isFalse);
      expect(c.read(discoverControllerProvider).likeLimitHit, 2);
      await Future<void>.delayed(Duration.zero);
      expect((await db.collection('users/viewer/swipes').get()).docs, isEmpty);

      expect(controller.swipe(0, SwipeDirection.pass), isTrue);
    });

    test('the like limit lifts once 24 hours have passed', () async {
      await save(person('bob'));
      final c = container(
        private: PrivateProfile(
          likesToday: 50,
          likesResetAt: DateTime.now().subtract(const Duration(hours: 25)),
        ),
      );
      final controller = await start(c);

      expect(controller.isLikeLimitReached, isFalse);
      expect(controller.swipe(0, SwipeDirection.like), isTrue);
    });

    test('deals 20 cards at a time and the rest in the next deck', () async {
      for (var i = 0; i < 25; i++) {
        await save(person('p${i.toString().padLeft(2, '0')}'));
      }
      final c = container();
      final controller = await start(c);

      final first = c.read(discoverControllerProvider);
      expect(first.cards, hasLength(DiscoverController.batchSize));

      for (var i = 0; i < first.cards.length; i++) {
        controller.swipe(i, SwipeDirection.pass);
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await controller.onDeckFinished();

      final second = c.read(discoverControllerProvider);
      expect(second.deckId, greaterThan(first.deckId));
      expect(second.cards, hasLength(5));
      final firstIds = {for (final card in first.cards) card.user.id};
      expect(second.cards.any((card) => firstIds.contains(card.user.id)), isFalse);
    });

    test('shows the empty state after the last person is swiped', () async {
      await save(person('bob'));
      final c = container();
      final controller = await start(c);

      controller.swipe(0, SwipeDirection.pass);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await controller.onDeckFinished();

      expect(c.read(discoverControllerProvider).status, DiscoverStatus.empty);
    });
  });

  group('screens', () {
    Widget wrap(Widget screen, {AppUser? profile}) {
      return ProviderScope(
        overrides: overrides(profile: profile),
        child: MaterialApp(theme: PairUpTheme.light(), home: screen),
      );
    }

    testWidgets('Discover shows the card with name, age, job and distance', (tester) async {
      await save(person('Rohan'));
      await tester.pumpWidget(wrap(const DiscoverScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Rohan, 28'), findsOneWidget);
      expect(find.text('Designer · ${Strings.kmAway(1)}'), findsOneWidget);
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.byTooltip(Strings.pass), findsOneWidget);
      expect(find.byTooltip(Strings.superLike), findsOneWidget);
      expect(find.byTooltip(Strings.like), findsOneWidget);
    });

    testWidgets('the like button records a like and reaches the empty state', (tester) async {
      await save(person('Rohan'));
      await tester.pumpWidget(wrap(const DiscoverScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(Strings.like));
      await tester.pumpAndSettle();

      expect((await db.doc('users/viewer/swipes/Rohan').get()).data()!['direction'], 'like');
      expect(find.text(Strings.discoverEmptyTitle), findsOneWidget);
    });

    testWidgets('dragging a card does nothing; only the buttons swipe', (tester) async {
      await save(person('Rohan'));
      await tester.pumpWidget(wrap(const DiscoverScreen()));
      await tester.pumpAndSettle();

      for (final offset in const [Offset(500, 0), Offset(-500, 0), Offset(0, -500)]) {
        await tester.drag(find.text('Rohan, 28'), offset);
        await tester.pumpAndSettle();
      }

      expect(find.text('Rohan, 28'), findsOneWidget);
      expect((await db.collection('users/viewer/swipes').get()).docs, isEmpty);

      await tester.tap(find.byTooltip(Strings.pass));
      await tester.pumpAndSettle();
      expect((await db.doc('users/viewer/swipes/Rohan').get()).data()!['direction'], 'pass');
    });

    testWidgets('Discover shows the empty state when nobody is nearby', (tester) async {
      await tester.pumpWidget(wrap(const DiscoverScreen()));
      await tester.pumpAndSettle();

      expect(find.text(Strings.discoverEmptyTitle), findsOneWidget);
      expect(find.text(Strings.discoverEmptyAction), findsOneWidget);
    });

    testWidgets('Check again finds someone who joined after the first search', (tester) async {
      await tester.pumpWidget(wrap(const DiscoverScreen()));
      await tester.pumpAndSettle();
      expect(find.text(Strings.discoverEmptyTitle), findsOneWidget);

      await save(person('Rohan'));
      await tester.tap(find.text(Strings.discoverCheckAgain));
      await tester.pumpAndSettle();

      expect(find.text('Rohan, 28'), findsOneWidget);
    });

    testWidgets('discovery settings show the saved filters', (tester) async {
      final profile = viewer.copyWith(
        maxDistanceKm: 30,
        ageRange: const AgeRange(min: 24, max: 32),
      );
      await tester.pumpWidget(wrap(const DiscoverySettingsScreen(), profile: profile));
      await tester.pumpAndSettle();

      expect(find.text(Strings.km(30)), findsOneWidget);
      expect(find.text(Strings.ageRangeValue(24, 32)), findsOneWidget);
      final men = tester.widget<CheckboxListTile>(
        find.widgetWithText(CheckboxListTile, Strings.showMen),
      );
      expect(men.value, isTrue);
    });

    testWidgets('unticking the last preference is ignored', (tester) async {
      await tester.pumpWidget(wrap(const DiscoverySettingsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(CheckboxListTile, Strings.showMen));
      await tester.pumpAndSettle();

      final saved = await db.doc('users/viewer').get();
      expect(saved.data()!['interestedIn'], ['man']);
    });

    testWidgets('adding a preference saves it', (tester) async {
      await tester.pumpWidget(wrap(const DiscoverySettingsScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(CheckboxListTile, Strings.showWomen));
      await tester.pumpAndSettle();

      final saved = await db.doc('users/viewer').get();
      expect(saved.data()!['interestedIn'], ['man', 'woman']);
    });
  });
}
