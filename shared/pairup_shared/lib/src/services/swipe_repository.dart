import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/swipe.dart';
import 'firestore_paths.dart';

/// Writes swipes to `users/{uid}/swipes/{targetUid}`.
///
/// The client only records the swipe; the `onSwipeCreated` Function decides
/// whether it makes a match and enforces the daily like limit.
class SwipeRepository {
  SwipeRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _swipes(String uid) =>
      _db.collection(FirestorePaths.users).doc(uid).collection(FirestorePaths.swipes);

  Future<void> swipe({
    required String uid,
    required String targetUid,
    required SwipeDirection direction,
  }) {
    return _swipes(
      uid,
    ).doc(targetUid).set({'direction': direction.name, 'createdAt': FieldValue.serverTimestamp()});
  }

  /// Uids this user has already swiped on, so Discover can leave them out.
  Future<Set<String>> swipedUids(String uid) async {
    final snapshot = await _swipes(uid).get();
    return {for (final doc in snapshot.docs) doc.id};
  }

  Future<Swipe?> getSwipe({required String uid, required String targetUid}) async {
    final doc = await _swipes(uid).doc(targetUid).get();
    return doc.exists ? Swipe.fromDoc(doc) : null;
  }
}
