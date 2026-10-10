import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  // Jaipur city centre.
  const jaipur = (26.91, 75.79);

  AppUser person(
    String id, {
    Gender gender = Gender.man,
    List<Gender> interestedIn = const [Gender.woman],
    int age = 28,
    (double, double) at = jaipur,
    bool profileComplete = true,
    bool isActive = true,
    bool isBanned = false,
  }) {
    final point = GeoPoint(at.$1, at.$2);
    return AppUser(
      id: id,
      name: id,
      age: age,
      gender: gender,
      interestedIn: interestedIn,
      photos: const ['a.jpg', 'b.jpg'],
      geopoint: point,
      geohash: UserLocation.from(latitude: at.$1, longitude: at.$2).geohash,
      profileComplete: profileComplete,
      isActive: isActive,
      isBanned: isBanned,
    );
  }

  final viewer = person(
    'viewer',
    gender: Gender.woman,
    interestedIn: const [Gender.man],
  ).copyWith(ageRange: const AgeRange(min: 24, max: 32), maxDistanceKm: 25);

  group('geohash cells', () {
    test('precision shrinks as the radius grows', () {
      expect(DiscoveryRepository.geohashPrecisionFor(2), 5);
      expect(DiscoveryRepository.geohashPrecisionFor(10), 4);
      expect(DiscoveryRepository.geohashPrecisionFor(100), 3);
    });

    test('searches the centre cell and its eight neighbours', () {
      final cells = DiscoveryRepository.searchCells(const GeoPoint(26.91, 75.79), 10);
      expect(cells, hasLength(9));
      expect(cells.every((c) => c.length == 4), isTrue);
      expect(cells.toSet(), hasLength(9));
    });
  });

  group('DiscoveryRepository.evaluate', () {
    DiscoverCandidate? check(AppUser candidate, {Set<String> excluded = const {}}) {
      return DiscoveryRepository.evaluate(
        viewer: viewer,
        candidate: candidate,
        excludedUids: excluded,
      );
    }

    test('accepts a nearby person in range with mutual interest', () {
      final result = check(person('bob'));
      expect(result, isNotNull);
      expect(result!.distanceKm, 1, reason: 'distance is never shown as 0');
    });

    test('rejects the viewer themselves and excluded people', () {
      expect(check(viewer), isNull);
      expect(check(person('bob'), excluded: {'bob'}), isNull);
    });

    test('rejects people outside the age range', () {
      expect(check(person('young', age: 23)), isNull);
      expect(check(person('old', age: 33)), isNull);
      expect(check(person('edge', age: 24)), isNotNull);
    });

    test('rejects people who are not interested in the viewer\'s gender', () {
      expect(check(person('bob', interestedIn: const [Gender.man])), isNull);
    });

    test('rejects people beyond the distance limit', () {
      // Ajmer is about 115 km from Jaipur.
      expect(check(person('far', at: (26.45, 74.64))), isNull);
      // About 11 km away.
      final near = check(person('near', at: (26.99, 75.86)));
      expect(near, isNotNull);
      expect(near!.distanceKm, inInclusiveRange(9, 13));
    });

    test('rejects incomplete, paused and banned profiles', () {
      expect(check(person('a', profileComplete: false)), isNull);
      expect(check(person('b', isActive: false)), isNull);
      expect(check(person('c', isBanned: true)), isNull);
    });

    test('rejects everyone when the viewer has no location', () {
      final lost = viewer.copyWith(geopoint: null);
      expect(
        DiscoveryRepository.evaluate(
          viewer: lost,
          candidate: person('bob'),
          excludedUids: const {},
        ),
        isNull,
      );
    });
  });

  group('DiscoveryRepository.fetchCandidates', () {
    late FakeFirebaseFirestore db;
    late DiscoveryRepository discovery;

    Future<void> save(AppUser user) => db.doc('users/${user.id}').set(user.toFirestore());

    setUp(() async {
      db = FakeFirebaseFirestore();
      discovery = DiscoveryRepository(db);
      await save(viewer);
      await save(person('near'));
      await save(person('mid', at: (26.99, 75.86)));
      await save(person('far', at: (26.45, 74.64)));
      await save(person('woman', gender: Gender.woman, interestedIn: const [Gender.woman]));
      await save(person('paused', isActive: false));
      await save(person('swiped'));
    });

    test('returns matching people nearest first', () async {
      final result = await discovery.fetchCandidates(viewer: viewer, excludedUids: {'swiped'});

      expect([for (final c in result) c.user.id], ['near', 'mid']);
      expect(result.first.distanceKm, lessThan(result.last.distanceKm));
    });

    test('returns nothing without a location or a preference', () async {
      expect(
        await discovery.fetchCandidates(
          viewer: viewer.copyWith(geopoint: null),
          excludedUids: const {},
        ),
        isEmpty,
      );
      expect(
        await discovery.fetchCandidates(
          viewer: viewer.copyWith(interestedIn: const []),
          excludedUids: const {},
        ),
        isEmpty,
      );
    });
  });
}
