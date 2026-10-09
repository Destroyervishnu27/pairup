import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../utils/converters.dart';

part 'app_user.freezed.dart';
part 'app_user.g.dart';

/// Gender of a user, also used for "interested in".
enum Gender { man, woman, other }

/// Age range a user wants to see in Discover.
@freezed
abstract class AgeRange with _$AgeRange {
  const factory AgeRange({@Default(18) int min, @Default(35) int max}) = _AgeRange;

  factory AgeRange.fromJson(Map<String, dynamic> json) => _$AgeRangeFromJson(json);
}

/// Public profile stored at `users/{uid}`.
///
/// Sensitive data (phone, DOB, exact location, FCM tokens) lives in
/// `PrivateProfile`, never here.
@freezed
abstract class AppUser with _$AppUser {
  const AppUser._();

  const factory AppUser({
    /// The uid; it is the document id and is not stored inside the document.
    @Default('') String id,
    @Default('') String name,

    /// Stored (not computed) so discovery queries stay cheap; a Function keeps it
    /// in step with the DOB.
    @Default(0) int age,
    Gender? gender,
    @Default(<Gender>[]) List<Gender> interestedIn,
    @Default('') String bio,
    @Default(<String>[]) List<String> interests,

    /// Photo download URLs; the first one is the primary photo.
    @Default(<String>[]) List<String> photos,
    String? job,
    String? city,
    String? geohash,

    /// Approximate position used for distance; never shown to other users.
    @GeoPointConverter() GeoPoint? geopoint,
    @Default(AgeRange()) AgeRange ageRange,
    @Default(50) int maxDistanceKm,
    @Default(false) bool profileComplete,

    /// False while the account is paused; paused users are hidden from Discover.
    @Default(true) bool isActive,
    @Default(false) bool isVerified,
    @Default(false) bool isBanned,
    @TimestampConverter() DateTime? lastActive,
    @TimestampConverter() DateTime? createdAt,
  }) = _AppUser;

  factory AppUser.fromJson(Map<String, dynamic> json) => _$AppUserFromJson(json);

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      AppUser.fromJson({...?doc.data(), 'id': doc.id});

  /// Document data without the id.
  Map<String, dynamic> toFirestore() => toJson()..remove('id');

  String? get primaryPhoto => photos.isEmpty ? null : photos.first;
}
