import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../utils/converters.dart';

part 'moderation.freezed.dart';
part 'moderation.g.dart';

/// Where a flagged photo is in the review queue.
enum PhotoReviewStatus { pending, approved, removed }

/// A photo flagged by SafeSearch, stored at `photoReviews/{auto id}` by the
/// `onPhotoUploaded` Function. The photo is off the profile until approved.
@freezed
abstract class PhotoReview with _$PhotoReview {
  const PhotoReview._();

  const factory PhotoReview({
    @Default('') String id,
    required String uid,
    required String storagePath,

    /// Download URL that was removed from the profile; null if it was not there.
    String? photoUrl,
    @Default('UNKNOWN') String adult,
    @Default('UNKNOWN') String violence,
    @Default('UNKNOWN') String racy,
    @Default(PhotoReviewStatus.pending) PhotoReviewStatus status,
    String? handledBy,
    @TimestampConverter() DateTime? createdAt,
  }) = _PhotoReview;

  factory PhotoReview.fromJson(Map<String, dynamic> json) => _$PhotoReviewFromJson(json);

  factory PhotoReview.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      PhotoReview.fromJson({...?doc.data(), 'id': doc.id});
}

/// Where a selfie verification request stands.
enum VerificationStatus { pending, approved, rejected }

/// A selfie verification request stored at `verifications/{uid}`.
@freezed
abstract class Verification with _$Verification {
  const Verification._();

  const factory Verification({
    /// The uid of the user asking to be verified; it is the document id.
    @Default('') String uid,
    required String selfieUrl,
    @Default(VerificationStatus.pending) VerificationStatus status,
    String? handledBy,
    @TimestampConverter() DateTime? createdAt,
  }) = _Verification;

  factory Verification.fromJson(Map<String, dynamic> json) => _$VerificationFromJson(json);

  factory Verification.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Verification.fromJson({...?doc.data(), 'uid': doc.id});
}

/// An account with an admin role, as returned by the `listAdmins` Function.
@freezed
abstract class AdminAccount with _$AdminAccount {
  const factory AdminAccount({
    required String uid,
    String? email,
    required String role,
    @Default(false) bool disabled,
  }) = _AdminAccount;

  factory AdminAccount.fromJson(Map<String, dynamic> json) => _$AdminAccountFromJson(json);
}

/// Result of a broadcast push.
@freezed
abstract class BroadcastResult with _$BroadcastResult {
  const factory BroadcastResult({
    @Default(0) int users,
    @Default(0) int delivered,
    @Default(0) int failed,
  }) = _BroadcastResult;

  factory BroadcastResult.fromJson(Map<String, dynamic> json) => _$BroadcastResultFromJson(json);
}
