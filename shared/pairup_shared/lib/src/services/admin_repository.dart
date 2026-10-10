import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';

import '../models/admin_settings.dart';
import '../models/app_user.dart';
import '../models/daily_stats.dart';
import 'auth_repository.dart';
import 'firestore_paths.dart';

/// Admin-only reads and actions. Security rules and the callable Functions
/// check the caller's `role` claim; this class does not.
class AdminRepository {
  AdminRepository(this._db, this._functions);

  final FirebaseFirestore _db;
  final FirebaseFunctions _functions;

  DocumentReference<Map<String, dynamic>> get _settings =>
      _db.collection(FirestorePaths.adminSettings).doc(FirestorePaths.adminSettingsDoc);

  CollectionReference<Map<String, dynamic>> get _users => _db.collection(FirestorePaths.users);

  /// App settings; emits the defaults until the document has been saved once.
  Stream<AdminSettings> watchSettings() => _settings.snapshots().map(
    (doc) => doc.exists ? AdminSettings.fromJson(doc.data()!) : const AdminSettings(),
  );

  Future<void> saveSettings(AdminSettings settings) => _settings.set(settings.toJson());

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

  /// Gives [email] an admin role, or removes it when [role] is null. SuperAdmin only.
  Future<void> setAdminRole({required String email, required AdminRole? role}) =>
      _call('setAdminRole', {'email': email.trim(), 'role': role?.name});

  Future<void> _call(String name, Map<String, Object?> data) =>
      _functions.httpsCallable(name).call<Object?>(data);
}
