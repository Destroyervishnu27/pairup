import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../utils/converters.dart';

part 'swipe.freezed.dart';
part 'swipe.g.dart';

/// Right = like, left = pass, up = super like.
enum SwipeDirection {
  like,
  pass,
  superlike;

  /// Likes and super likes count towards a match and the daily limit.
  bool get isPositive => this != SwipeDirection.pass;
}

/// A swipe stored at `users/{uid}/swipes/{targetUid}`.
@freezed
abstract class Swipe with _$Swipe {
  const Swipe._();

  const factory Swipe({
    /// Uid of the person swiped on; it is the document id.
    @Default('') String targetUid,
    required SwipeDirection direction,
    @TimestampConverter() DateTime? createdAt,
  }) = _Swipe;

  factory Swipe.fromJson(Map<String, dynamic> json) => _$SwipeFromJson(json);

  factory Swipe.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Swipe.fromJson({...?doc.data(), 'targetUid': doc.id});

  Map<String, dynamic> toFirestore() => toJson()..remove('targetUid');
}
