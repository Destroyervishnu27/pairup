import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/match.dart';
import 'firestore_paths.dart';

/// Reads matches. Matches are created only by the `onSwipeCreated` Function;
/// the client may only update its own unread count, typing flag and unmatch.
class MatchRepository {
  MatchRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _matches =>
      _db.collection(FirestorePaths.matches);

  /// Active matches of [uid], most recent conversation first.
  Stream<List<Match>> watchMatches(String uid) {
    return _matches
        .where('users', arrayContains: uid)
        .where('isActive', isEqualTo: true)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map((snapshot) => [for (final doc in snapshot.docs) Match.fromDoc(doc)]);
  }

  Stream<Match?> watchMatch(String matchId) =>
      _matches.doc(matchId).snapshots().map((doc) => doc.exists ? Match.fromDoc(doc) : null);

  Future<Match?> getMatch(String matchId) async {
    final doc = await _matches.doc(matchId).get();
    return doc.exists ? Match.fromDoc(doc) : null;
  }

  /// Uids [uid] has ever matched with, so Discover can leave them out.
  Future<Set<String>> matchedUids(String uid) async {
    final snapshot = await _matches.where('users', arrayContains: uid).get();
    return {
      for (final doc in snapshot.docs) Match.fromDoc(doc).otherUid(uid),
    }..remove('');
  }

  /// Clears [uid]'s unread badge when they open the chat.
  Future<void> markRead({required String matchId, required String uid}) =>
      _matches.doc(matchId).update({'unread.$uid': 0});

  /// Records that [uid] is typing right now; pass `isTyping: false` to clear it.
  Future<void> setTyping({required String matchId, required String uid, bool isTyping = true}) {
    return _matches.doc(matchId).update({
      'typing.$uid': isTyping ? FieldValue.serverTimestamp() : FieldValue.delete(),
    });
  }

  /// Deletes the conversation for [uid] only: earlier messages are hidden for
  /// them and the chat leaves their list until a new message arrives. The
  /// match itself stays; to end it for both, use [unmatch].
  Future<void> clearChat({required String matchId, required String uid}) {
    return _matches.doc(matchId).update({
      'clearedAt.$uid': FieldValue.serverTimestamp(),
      'unread.$uid': 0,
    });
  }

  /// Ends the match; the chat disappears for both users.
  Future<void> unmatch(String matchId) => _matches.doc(matchId).update({'isActive': false});
}
