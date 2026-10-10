import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/private_profile.dart';
import 'firestore_paths.dart';

/// Reads and writes `users/{uid}` and `users/{uid}/private/data`.
///
/// Clients never write the protected fields `isVerified` and `isBanned`;
/// security rules reject them.
class UserRepository {
  UserRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection(FirestorePaths.users);

  DocumentReference<Map<String, dynamic>> _user(String uid) => _users.doc(uid);

  DocumentReference<Map<String, dynamic>> _private(String uid) =>
      _user(uid).collection(FirestorePaths.private).doc(FirestorePaths.privateDoc);

  /// Emits null while the profile document does not exist yet (before onboarding).
  Stream<AppUser?> watchUser(String uid) =>
      _user(uid).snapshots().map((doc) => doc.exists ? AppUser.fromDoc(doc) : null);

  Future<AppUser?> getUser(String uid) async {
    final doc = await _user(uid).get();
    return doc.exists ? AppUser.fromDoc(doc) : null;
  }

  /// Loads several profiles; ids that do not exist are left out.
  Future<List<AppUser>> getUsers(Iterable<String> uids) async {
    final docs = await Future.wait(uids.toSet().map((uid) => _user(uid).get()));
    return [
      for (final doc in docs)
        if (doc.exists) AppUser.fromDoc(doc),
    ];
  }

  Stream<PrivateProfile?> watchPrivate(String uid) => _private(
    uid,
  ).snapshots().map((doc) => doc.exists ? PrivateProfile.fromJson(doc.data()!) : null);

  Future<PrivateProfile?> getPrivate(String uid) async {
    final doc = await _private(uid).get();
    return doc.exists ? PrivateProfile.fromJson(doc.data()!) : null;
  }

  /// Age in whole years on [today] for someone born on [dob].
  static int ageFromDob(DateTime dob, {DateTime? today}) {
    final now = today ?? DateTime.now();
    final hadBirthday = now.month > dob.month || (now.month == dob.month && now.day >= dob.day);
    return now.year - dob.year - (hadBirthday ? 0 : 1);
  }

  /// Writes the profile collected during onboarding (steps 1–4).
  ///
  /// The public document gets the age, never the date of birth; the DOB and
  /// phone number go to the private document.
  Future<void> saveOnboardingProfile({
    required String uid,
    required String name,
    required DateTime dob,
    required Gender gender,
    required List<Gender> interestedIn,
    required List<String> photos,
    required String bio,
    required List<String> interests,
    String? phone,
  }) async {
    final exists = (await _user(uid).get()).exists;
    final batch = _db.batch()
      ..set(_user(uid), {
        'name': name.trim(),
        'age': ageFromDob(dob),
        'gender': gender.name,
        'interestedIn': [for (final g in interestedIn) g.name],
        'photos': photos,
        'bio': bio.trim(),
        'interests': interests,
        'isActive': true,
        'lastActive': FieldValue.serverTimestamp(),
        if (!exists) ...{
          'ageRange': const AgeRange().toJson(),
          'maxDistanceKm': const AppUser().maxDistanceKm,
          'profileComplete': false,
          'createdAt': FieldValue.serverTimestamp(),
        },
      }, SetOptions(merge: true))
      ..set(_private(uid), {
        'dob': Timestamp.fromDate(dob),
        'phone': ?phone,
      }, SetOptions(merge: true));
    await batch.commit();
  }

  /// Marks onboarding as finished (step 5), which lets the router into the app.
  Future<void> completeProfile(String uid) => _user(uid).update({'profileComplete': true});

  /// Updates the editable profile fields; null arguments are left unchanged.
  Future<void> updateProfile(
    String uid, {
    String? name,
    String? bio,
    List<String>? interests,
    List<String>? photos,
    String? job,
    String? city,
    Gender? gender,
  }) {
    return _user(uid).update({
      'name': ?name?.trim(),
      'bio': ?bio?.trim(),
      'interests': ?interests,
      'photos': ?photos,
      'job': ?job?.trim(),
      'city': ?city?.trim(),
      'gender': ?gender?.name,
    });
  }

  Future<void> updateDiscoverySettings(
    String uid, {
    AgeRange? ageRange,
    int? maxDistanceKm,
    List<Gender>? interestedIn,
  }) {
    return _user(uid).update({
      'ageRange': ?ageRange?.toJson(),
      'maxDistanceKm': ?maxDistanceKm,
      if (interestedIn != null) 'interestedIn': [for (final g in interestedIn) g.name],
    });
  }

  /// Stores the coarse position publicly and the exact one privately.
  Future<void> updateLocation(
    String uid, {
    required String geohash,
    required GeoPoint approximate,
    required GeoPoint exact,
    String? city,
  }) {
    final batch = _db.batch()
      ..update(_user(uid), {'geohash': geohash, 'geopoint': approximate, 'city': ?city})
      ..set(_private(uid), {'exactLocation': exact}, SetOptions(merge: true));
    return batch.commit();
  }

  /// Pauses (`false`) or resumes (`true`) the account; paused users are hidden
  /// from Discover.
  Future<void> setActive(String uid, {required bool isActive}) =>
      _user(uid).update({'isActive': isActive});

  Future<void> touchLastActive(String uid) =>
      _user(uid).update({'lastActive': FieldValue.serverTimestamp()});

  /// Switches push notifications off (`true`) or back on (`false`).
  Future<void> setNotificationsMuted(String uid, {required bool muted}) =>
      _private(uid).set({'notificationsMuted': muted}, SetOptions(merge: true));

  Future<void> addFcmToken(String uid, String token) => _private(uid).set({
    'fcmTokens': FieldValue.arrayUnion([token]),
  }, SetOptions(merge: true));

  Future<void> removeFcmToken(String uid, String token) => _private(uid).set({
    'fcmTokens': FieldValue.arrayRemove([token]),
  }, SetOptions(merge: true));
}
