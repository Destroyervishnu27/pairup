import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire_plus/geoflutterfire_plus.dart';

import '../models/app_user.dart';
import 'firestore_paths.dart';
import 'location_service.dart';

/// A person shown in Discover, with their rounded distance from the viewer.
class DiscoverCandidate {
  const DiscoverCandidate({required this.user, required this.distanceKm});

  final AppUser user;

  /// Whole kilometres, at least 1; the exact location is never shown.
  final int distanceKm;
}

/// Finds people near a user (requirements §10).
///
/// The server query narrows by gender, active state and geohash; everything
/// else is filtered on the client.
class DiscoveryRepository {
  DiscoveryRepository(this._db);

  final FirebaseFirestore _db;

  /// Documents read per geohash cell in one fetch.
  static const cellLimit = 40;

  /// Geohash length whose cells are at least [radiusKm] wide, so the centre
  /// cell plus its eight neighbours always cover the search circle.
  static int geohashPrecisionFor(double radiusKm) {
    if (radiusKm <= 4.8) return 5; // cells of about 4.9 km
    if (radiusKm <= 19.5) return 4; // about 39 km x 19.5 km
    return 3; // about 156 km
  }

  /// The centre cell and its neighbours for a search of [radiusKm] around [center].
  static List<String> searchCells(GeoPoint center, double radiusKm) {
    final precision = geohashPrecisionFor(radiusKm);
    final centerCell = GeoFirePoint(center).geohash.substring(0, precision);
    return {centerCell, ...neighborGeohashesOf(geohash: centerCell)}.toList();
  }

  /// Whether [candidate] should be shown to [viewer]; the checks the server
  /// query cannot make. Returns the candidate with a distance, or null.
  static DiscoverCandidate? evaluate({
    required AppUser viewer,
    required AppUser candidate,
    required Set<String> excludedUids,
  }) {
    final viewerPoint = viewer.geopoint;
    final candidatePoint = candidate.geopoint;
    final viewerGender = viewer.gender;
    if (viewerPoint == null || candidatePoint == null || viewerGender == null) return null;

    if (candidate.id == viewer.id || excludedUids.contains(candidate.id)) return null;
    if (!candidate.profileComplete || !candidate.isActive || candidate.isBanned) return null;
    if (candidate.age < viewer.ageRange.min || candidate.age > viewer.ageRange.max) return null;
    // Mutual interest: they must also want to see people of the viewer's gender.
    if (!candidate.interestedIn.contains(viewerGender)) return null;

    final distance = LocationService.distanceKm(viewerPoint, candidatePoint);
    if (distance > viewer.maxDistanceKm) return null;

    return DiscoverCandidate(user: candidate, distanceKm: distance < 1 ? 1 : distance.round());
  }

  /// People near [viewer] who pass every filter, nearest first.
  ///
  /// [excludedUids] holds everyone already swiped, matched or blocked.
  Future<List<DiscoverCandidate>> fetchCandidates({
    required AppUser viewer,
    required Set<String> excludedUids,
  }) async {
    final center = viewer.geopoint;
    if (center == null || viewer.interestedIn.isEmpty) return const [];

    final genders = [for (final g in viewer.interestedIn) g.name];
    final users = _db.collection(FirestorePaths.users);

    final snapshots = await Future.wait([
      for (final cell in searchCells(center, viewer.maxDistanceKm.toDouble()))
        users
            .where('gender', whereIn: genders)
            .where('isActive', isEqualTo: true)
            .orderBy('geohash')
            .startAt([cell])
            .endAt(['$cell~'])
            .limit(cellLimit)
            .get(),
    ]);

    final seen = <String>{};
    final candidates = <DiscoverCandidate>[];
    for (final snapshot in snapshots) {
      for (final doc in snapshot.docs) {
        if (!seen.add(doc.id)) continue;
        final candidate = evaluate(
          viewer: viewer,
          candidate: AppUser.fromDoc(doc),
          excludedUids: excludedUids,
        );
        if (candidate != null) candidates.add(candidate);
      }
    }
    return candidates..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  }
}
