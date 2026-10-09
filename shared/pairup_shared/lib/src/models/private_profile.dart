import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../utils/converters.dart';

part 'private_profile.freezed.dart';
part 'private_profile.g.dart';

/// Sensitive data stored at `users/{uid}/private/data`, readable only by its owner.
///
/// Never log or print any of these fields.
@freezed
abstract class PrivateProfile with _$PrivateProfile {
  const factory PrivateProfile({
    String? phone,
    @TimestampConverter() DateTime? dob,
    @GeoPointConverter() GeoPoint? exactLocation,
    @Default(<String>[]) List<String> fcmTokens,

    /// Likes sent since [likesResetAt]; maintained by the swipe Function.
    @Default(0) int likesToday,
    @TimestampConverter() DateTime? likesResetAt,
  }) = _PrivateProfile;

  factory PrivateProfile.fromJson(Map<String, dynamic> json) => _$PrivateProfileFromJson(json);

  /// Document id of the single private document.
  static const docId = 'data';
}
