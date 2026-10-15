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

  /// Hides a message for [uid] only; the other person still sees it.
  Future<void> deleteForMe({
    required String matchId,
    required String messageId,
    required String uid,
  }) {
    return _messages(matchId).doc(messageId).update({
      'deletedFor': FieldValue.arrayUnion([uid]),
    });
  }

  /// Deletes the sender's own message for both people: the text is removed and
  /// both see "This message was deleted".
  Future<void> deleteForEveryone({required String matchId, required String messageId}) {
    return _messages(matchId).doc(messageId).update({
      'deletedForEveryone': true,
      'text': '',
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
