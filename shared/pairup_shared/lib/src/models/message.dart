import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../utils/converters.dart';

part 'message.freezed.dart';
part 'message.g.dart';

/// A chat message stored at `matches/{matchId}/messages/{auto id}`.
@freezed
abstract class Message with _$Message {
  const Message._();

  const factory Message({
    @Default('') String id,
    required String senderId,
    @Default('') String text,
    String? imageUrl,

    /// Null for a moment after sending, until the server timestamp resolves.
    @TimestampConverter() DateTime? createdAt,

    /// Uids that have opened the chat since this message arrived.
    @Default(<String>[]) List<String> readBy,
  }) = _Message;

  factory Message.fromJson(Map<String, dynamic> json) => _$MessageFromJson(json);

  factory Message.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Message.fromJson({...?doc.data(), 'id': doc.id});

  Map<String, dynamic> toFirestore() => toJson()..remove('id');

  /// Longest text a message may carry.
  static const maxLength = 1000;

  bool isReadBy(String uid) => readBy.contains(uid);
}
