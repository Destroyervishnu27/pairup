import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/match_id.dart';
import 'firestore_paths.dart';

/// Blocks stored at `blocks/{blockerUid_blockedUid}`.
class BlockRepository {
  BlockRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _blocks => _db.collection(FirestorePaths.blocks);

  Future<void> block({required String blockerId, required String blockedId}) {
    return _blocks.doc(blockIdFor(blockerId: blockerId, blockedId: blockedId)).set({
      'blockerId': blockerId,
      'blockedId': blockedId,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> unblock({required String blockerId, required String blockedId}) =>
      _blocks.doc(blockIdFor(blockerId: blockerId, blockedId: blockedId)).delete();

  /// Everyone hidden from [uid]: people they blocked and people who blocked them.
  Future<Set<String>> hiddenUids(String uid) async {
    final results = await Future.wait([
      _blocks.where('blockerId', isEqualTo: uid).get(),
      _blocks.where('blockedId', isEqualTo: uid).get(),
    ]);
    return {
      for (final doc in results[0].docs) doc.data()['blockedId'] as String,
      for (final doc in results[1].docs) doc.data()['blockerId'] as String,
    };
  }

  /// Live set of the people [uid] blocked themselves.
  Stream<Set<String>> watchBlockedByMe(String uid) {
    return _blocks
        .where('blockerId', isEqualTo: uid)
        .snapshots()
        .map((snapshot) => {for (final doc in snapshot.docs) doc.data()['blockedId'] as String});
  }
}
