import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/admin_settings.dart';
import '../models/app_user.dart';
import '../models/daily_stats.dart';
import '../models/match.dart';
import '../models/message.dart';
import '../models/moderation.dart';
import 'auth_repository.dart';
import 'firestore_paths.dart';

/// Admin-only reads and actions. Security rules and the callable Functions
/// check the caller's `role` claim; this class does not.
class AdminRepository {
  AdminRepository(this._db, this._functions, this._storage);

  final FirebaseFirestore _db;
  final FirebaseFunctions _functions;
  final FirebaseStorage _storage;

  DocumentReference<Map<String, dynamic>> get _settings =>
      _db.collection(FirestorePaths.adminSettings).doc(FirestorePaths.adminSettingsDoc);

  CollectionReference<Map<String, dynamic>> get _users => _db.collection(FirestorePaths.users);

  CollectionReference<Map<String, dynamic>> get _matches =>
      _db.collection(FirestorePaths.matches);

  CollectionReference<Map<String, dynamic>> get _photoReviews =>
      _db.collection(FirestorePaths.photoReviews);

  CollectionReference<Map<String, dynamic>> get _verifications =>
      _db.collection(FirestorePaths.verifications);

  // ---------- Settings ----------

  /// App settings; emits the defaults until the document has been saved once.
  Stream<AdminSettings> watchSettings() => _settings.snapshots().map(
    (doc) => doc.exists ? AdminSettings.fromJson(doc.data()!) : const AdminSettings(),
  );

  Future<void> saveSettings(AdminSettings settings) => _settings.set(settings.toJson());

  // ---------- Dashboard ----------

  /// The last [days] daily totals, oldest first, for the sign-ups chart.
  Stream<List<DailyStats>> watchDailyStats({int days = 7}) {
    return _db
        .collection(FirestorePaths.stats)
        .orderBy(FieldPath.documentId, descending: true)
        .limit(days)
        .snapshots()
        .map((snapshot) => [for (final doc in snapshot.docs.reversed) DailyStats.fromDoc(doc)]);
  }

  Future<int> countUsers() async => (await _users.count().get()).count ?? 0;

  // ---------- Users ----------

  /// Newest users first.
  Stream<List<AppUser>> watchUsers({int limit = 50}) {
    return _users
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => [for (final doc in snapshot.docs) AppUser.fromDoc(doc)]);
  }

  /// Users whose name starts with [query] (case-sensitive, as stored).
  Future<List<AppUser>> searchUsers(String query, {int limit = 25}) async {
    final prefix = query.trim();
    if (prefix.isEmpty) return const [];
    final snapshot = await _users
        .orderBy('name')
        .startAt([prefix])
        .endAt(['$prefix'])
        .limit(limit)
        .get();
    return [for (final doc in snapshot.docs) AppUser.fromDoc(doc)];
  }

  /// Removes the verified badge so the user has to verify again.
  Future<void> resetVerification(String uid) => _users.doc(uid).update({'isVerified': false});

  /// Suspends (`true`) or restores (`false`) a user by pausing their profile.
  Future<void> setSuspended(String uid, {required bool suspended}) =>
      _users.doc(uid).update({'isActive': !suspended});

  /// Bans or unbans a user: sets `isBanned` and disables the Auth account.
  Future<void> banUser(String uid, {bool banned = true}) =>
      _call('banUser', {'uid': uid, 'banned': banned});

  /// Deletes a user's Auth account, Firestore documents and photos.
  Future<void> deleteUser(String uid) => _call('deleteAccount', {'uid': uid});

  // ---------- Matches ----------

  /// Every match a user is or was in, newest activity first.
  Future<List<Match>> matchesOf(String uid) async {
    final snapshot = await _matches.where('users', arrayContains: uid).get();
    final matches = [for (final doc in snapshot.docs) Match.fromDoc(doc)];
    return matches..sort(
      (a, b) => (b.lastMessageAt ?? DateTime(0)).compareTo(a.lastMessageAt ?? DateTime(0)),
    );
  }

  Future<Match?> getMatch(String matchId) async {
    final doc = await _matches.doc(matchId.trim()).get();
    return doc.exists ? Match.fromDoc(doc) : null;
  }

  Future<void> deactivateMatch(String matchId) =>
      _matches.doc(matchId).update({'isActive': false});

  /// The latest messages of a match, oldest first, as context for a report.
  Future<List<Message>> recentMessages(String matchId, {int limit = 30}) async {
    final snapshot = await _matches
        .doc(matchId)
        .collection(FirestorePaths.messages)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return [for (final doc in snapshot.docs.reversed) Message.fromDoc(doc)];
  }

  // ---------- Photo review ----------

  Stream<List<PhotoReview>> watchPhotoReviews({
    PhotoReviewStatus status = PhotoReviewStatus.pending,
    int limit = 50,
  }) {
    return _photoReviews
        .where('status', isEqualTo: status.name)
        .limit(limit)
        .snapshots()
        .map((snapshot) => [for (final doc in snapshot.docs) PhotoReview.fromDoc(doc)]);
  }

  /// Puts a flagged photo back on the profile.
  Future<void> approvePhoto(PhotoReview review, {required String handledBy}) async {
    final url = review.photoUrl;
    if (url != null) {
      await _users.doc(review.uid).update({
        'photos': FieldValue.arrayUnion([url]),
      });
    }
    await _photoReviews.doc(review.id).update({
      'status': PhotoReviewStatus.approved.name,
      'handledBy': handledBy,
    });
  }

  /// Deletes a flagged photo for good.
  Future<void> removePhoto(PhotoReview review, {required String handledBy}) async {
    try {
      await _storage.ref(review.storagePath).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
    await _photoReviews.doc(review.id).update({
      'status': PhotoReviewStatus.removed.name,
      'handledBy': handledBy,
    });
  }

  // ---------- Verifications ----------

  Stream<List<Verification>> watchVerifications({
    VerificationStatus status = VerificationStatus.pending,
    int limit = 50,
  }) {
    return _verifications
        .where('status', isEqualTo: status.name)
        .limit(limit)
        .snapshots()
        .map((snapshot) => [for (final doc in snapshot.docs) Verification.fromDoc(doc)]);
  }

  /// Approves or rejects a selfie; approval gives the user the verified badge.
  Future<void> decideVerification(
    String uid, {
    required bool approved,
    required String handledBy,
  }) async {
    await _verifications.doc(uid).update({
      'status': (approved ? VerificationStatus.approved : VerificationStatus.rejected).name,
      'handledBy': handledBy,
    });
    if (approved) await _users.doc(uid).update({'isVerified': true});
  }

  // ---------- Admin users and broadcast (superAdmin) ----------

  /// Gives [email] an admin role, or removes it when [role] is null.
  Future<void> setAdminRole({required String email, required AdminRole? role}) =>
      _call('setAdminRole', {'email': email.trim(), 'role': role?.name});

  Future<List<AdminAccount>> listAdmins() async {
    final result = await _functions.httpsCallable('listAdmins').call<Object?>();
    final list = (result.data as List<Object?>?) ?? const [];
    return [
      for (final item in list)
        if (item is Map) AdminAccount.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  /// Sends a push to all active users, or to those matching the given filters.
  Future<BroadcastResult> broadcastPush({
    required String title,
    required String body,
    String? city,
    Gender? gender,
    int? minAge,
    int? maxAge,
  }) async {
    final result = await _functions.httpsCallable('broadcastPush').call<Object?>({
      'title': title.trim(),
      'body': body.trim(),
      'segment': {
        if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
        'gender': ?gender?.name,
        'minAge': ?minAge,
        'maxAge': ?maxAge,
      },
    });
    return BroadcastResult.fromJson(Map<String, dynamic>.from(result.data! as Map));
  }

  Future<void> _call(String name, Map<String, Object?> data) =>
      _functions.httpsCallable(name).call<Object?>(data);
}
