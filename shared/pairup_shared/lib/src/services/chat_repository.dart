import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/message.dart';
import 'firestore_paths.dart';

/// Reads and sends messages in `matches/{matchId}/messages`.
///
/// The `onMessageCreated` Function updates the match's last message, the
/// receiver's unread count and sends the push.
class ChatRepository {
  ChatRepository(this._db);

  final FirebaseFirestore _db;

  /// Messages loaded per page.
  static const pageSize = 30;

  CollectionReference<Map<String, dynamic>> _messages(String matchId) =>
      _db.collection(FirestorePaths.matches).doc(matchId).collection(FirestorePaths.messages);

  /// The latest [limit] messages, newest first. Raise [limit] to load older pages.
  Stream<List<Message>> watchMessages(String matchId, {int limit = pageSize}) {
    return _messages(matchId)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => [for (final doc in snapshot.docs) Message.fromDoc(doc)]);
  }

  /// Sends [text] after trimming it; empty messages are ignored.
  Future<void> sendMessage({
    required String matchId,
    required String senderId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final body = trimmed.length > Message.maxLength
        ? trimmed.substring(0, Message.maxLength)
        : trimmed;

    await _messages(matchId).add({
      'senderId': senderId,
      'text': body,
      'createdAt': FieldValue.serverTimestamp(),
      'readBy': <String>[],
    });
  }

  /// Adds [uid] to `readBy` on every message in [messages] they have not read yet.
  Future<void> markMessagesRead({
    required String matchId,
    required String uid,
    required Iterable<Message> messages,
  }) async {
    final unread = messages.where((m) => m.senderId != uid && !m.isReadBy(uid) && m.id.isNotEmpty);
    if (unread.isEmpty) return;

    final batch = _db.batch();
    for (final message in unread) {
      batch.update(_messages(matchId).doc(message.id), {
        'readBy': FieldValue.arrayUnion([uid]),
      });
    }
    await batch.commit();
  }
}
