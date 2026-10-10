import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../utils/converters.dart';

part 'match.freezed.dart';
part 'match.g.dart';

/// A mutual like, stored at `matches/{uidA_uidB sorted}`.
///
/// Created only by the `onSwipeCreated` Cloud Function; clients never write it.
@freezed
abstract class Match with _$Match {
  const Match._();

  const factory Match({
    @Default('') String id,

    /// The two uids, sorted.
    @Default(<String>[]) List<String> users,
    @TimestampConverter() DateTime? createdAt,
    /// Null until the first message is sent.
    String? lastMessage,

    /// Time of the last message; the match Function sets it to [createdAt] at
    /// first so new matches sort correctly in the list.
    @TimestampConverter() DateTime? lastMessageAt,

    /// Unread message count per uid.
    @Default(<String, int>{}) Map<String, int> unread,

    /// False after an unmatch; the chat is hidden for both users.
    @Default(true) bool isActive,

    /// When each uid last typed.
    @TimestampConverter() @Default(<String, DateTime>{}) Map<String, DateTime> typing,
  }) = _Match;

  factory Match.fromJson(Map<String, dynamic> json) => _$MatchFromJson(json);

  factory Match.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Match.fromJson({...?doc.data(), 'id': doc.id});

  /// A typing timestamp older than this no longer counts as typing.
  static const typingTimeout = Duration(seconds: 5);

  /// The uid of the other person in the match.
  String otherUid(String myUid) => users.firstWhere((uid) => uid != myUid, orElse: () => '');

  int unreadFor(String uid) => unread[uid] ?? 0;

  /// No message has been sent yet.
  bool get isNew => lastMessage == null;

  bool isTyping(String uid, {DateTime? now}) {
    final typedAt = typing[uid];
    if (typedAt == null) return false;
    return (now ?? DateTime.now()).difference(typedAt).abs() < typingTimeout;
  }
}
