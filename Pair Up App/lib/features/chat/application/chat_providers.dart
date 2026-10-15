import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/analytics.dart';

/// How many messages a chat is currently showing; grows as older pages load.
class ChatPageLimit extends Notifier<int> {
  ChatPageLimit(this.matchId);

  final String matchId;

  @override
  int build() => ChatRepository.pageSize;

  /// Loads one more page of older messages.
  void loadMore() => state += ChatRepository.pageSize;
}

final chatPageLimitProvider = NotifierProvider.autoDispose.family<ChatPageLimit, int, String>(
  ChatPageLimit.new,
);

/// The newest messages of a match, newest first.
final messagesProvider = StreamProvider.autoDispose.family<List<Message>, String>((ref, matchId) {
  final limit = ref.watch(chatPageLimitProvider(matchId));
  return ref.watch(chatRepositoryProvider).watchMessages(matchId, limit: limit);
});

/// Sends messages and keeps read receipts and the typing flag up to date.
class ChatActions {
  ChatActions(this._ref);

  final Ref _ref;

  /// Typing is re-announced at most this often; it expires after
  /// `Match.typingTimeout` on the other side.
  static const typingInterval = Duration(seconds: 3);

  final _lastTypingAt = <String, DateTime>{};

  String? get _uid => _ref.read(currentUidProvider);

  /// Returns false when the message could not be sent.
  Future<bool> send(String matchId, String text) async {
    final uid = _uid;
    if (uid == null || text.trim().isEmpty) return false;
    _lastTypingAt.remove(matchId);
    try {
      await _ref
          .read(chatRepositoryProvider)
          .sendMessage(matchId: matchId, senderId: uid, text: text);
      _ref.read(analyticsProvider).messageSent();
      return true;
    } on Exception {
      return false;
    }
  }

  /// Tells the other person the user is typing, without writing on every key.
  void typing(String matchId) {
    final uid = _uid;
    if (uid == null) return;
    final now = DateTime.now();
    final last = _lastTypingAt[matchId];
    if (last != null && now.difference(last) < typingInterval) return;
    _lastTypingAt[matchId] = now;
    _ref.read(matchRepositoryProvider).setTyping(matchId: matchId, uid: uid).ignore();
  }

  /// Hides [message] for the signed-in user only. Returns false on failure.
  Future<bool> deleteForMe(String matchId, Message message) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _ref
          .read(chatRepositoryProvider)
          .deleteForMe(matchId: matchId, messageId: message.id, uid: uid);
      return true;
    } on Exception {
      return false;
    }
  }

  /// Deletes the user's own [message] for both people. Returns false on failure.
  Future<bool> deleteForEveryone(String matchId, Message message) async {
    final uid = _uid;
    if (uid == null || !message.canDeleteForEveryone(uid)) return false;
    try {
      await _ref
          .read(chatRepositoryProvider)
          .deleteForEveryone(matchId: matchId, messageId: message.id);
      return true;
    } on Exception {
      return false;
    }
  }

  /// Deletes the whole conversation for the signed-in user only.
  Future<bool> deleteChat(String matchId) async {
    final uid = _uid;
    if (uid == null) return false;
    try {
      await _ref.read(matchRepositoryProvider).clearChat(matchId: matchId, uid: uid);
      return true;
    } on Exception {
      return false;
    }
  }

  /// Marks everything the user can see as read: message receipts and the badge.
  Future<void> markRead(Match match, List<Message> messages) async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _ref
          .read(chatRepositoryProvider)
          .markMessagesRead(matchId: match.id, uid: uid, messages: messages);
      if (match.unreadFor(uid) > 0) {
        await _ref.read(matchRepositoryProvider).markRead(matchId: match.id, uid: uid);
      }
    } on Exception {
      // Receipts are best effort; they are retried on the next update.
    }
  }
}

final chatActionsProvider = Provider<ChatActions>(ChatActions.new);
