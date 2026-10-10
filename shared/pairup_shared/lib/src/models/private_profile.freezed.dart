// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'private_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PrivateProfile {

 String? get phone;@TimestampConverter() DateTime? get dob;@GeoPointConverter() GeoPoint? get exactLocation; List<String> get fcmTokens;/// True when the user has switched push notifications off in settings.
 bool get notificationsMuted;/// Likes sent since [likesResetAt]; maintained by the swipe Function.
 int get likesToday;@TimestampConverter() DateTime? get likesResetAt;
/// Create a copy of PrivateProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PrivateProfileCopyWith<PrivateProfile> get copyWith => _$PrivateProfileCopyWithImpl<PrivateProfile>(this as PrivateProfile, _$identity);

  /// Serializes this PrivateProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PrivateProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PrivateProfile&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.dob, _this.dob) || other.dob == _this.dob)&&(identical(other.exactLocation, _this.exactLocation) || other.exactLocation == _this.exactLocation)&&const DeepCollectionEquality().equals(other.fcmTokens, _this.fcmTokens)&&(identical(other.notificationsMuted, _this.notificationsMuted) || other.notificationsMuted == _this.notificationsMuted)&&(identical(other.likesToday, _this.likesToday) || other.likesToday == _this.likesToday)&&(identical(other.likesResetAt, _this.likesResetAt) || other.likesResetAt == _this.likesResetAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PrivateProfile;
  return Object.hash(runtimeType,_this.phone,_this.dob,_this.exactLocation,const DeepCollectionEquality().hash(_this.fcmTokens),_this.notificationsMuted,_this.likesToday,_this.likesResetAt);
}

@override
String toString() {
  final _this = this as PrivateProfile;
  return 'PrivateProfile(phone: ${_this.phone}, dob: ${_this.dob}, exactLocation: ${_this.exactLocation}, fcmTokens: ${_this.fcmTokens}, notificationsMuted: ${_this.notificationsMuted}, likesToday: ${_this.likesToday}, likesResetAt: ${_this.likesResetAt})';
}


}

/// @nodoc
abstract mixin class $PrivateProfileCopyWith<$Res>  {
  factory $PrivateProfileCopyWith(PrivateProfile value, $Res Function(PrivateProfile) _then) = _$PrivateProfileCopyWithImpl;
@useResult
$Res call({
 String? phone,@TimestampConverter() DateTime? dob,@GeoPointConverter() GeoPoint? exactLocation, List<String> fcmTokens, bool notificationsMuted, int likesToday,@TimestampConverter() DateTime? likesResetAt
});




}
/// @nodoc
class _$PrivateProfileCopyWithImpl<$Res>
    implements $PrivateProfileCopyWith<$Res> {
  _$PrivateProfileCopyWithImpl(this._self, this._then);

  final PrivateProfile _self;
  final $Res Function(PrivateProfile) _then;

/// Create a copy of PrivateProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phone = freezed,Object? dob = freezed,Object? exactLocation = freezed,Object? fcmTokens = null,Object? notificationsMuted = null,Object? likesToday = null,Object? likesResetAt = freezed,}) {
  return _then(PrivateProfile(
phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,dob: freezed == dob ? _self.dob : dob // ignore: cast_nullable_to_non_nullable
as DateTime?,exactLocation: freezed == exactLocation ? _self.exactLocation : exactLocation // ignore: cast_nullable_to_non_nullable
as GeoPoint?,fcmTokens: null == fcmTokens ? _self.fcmTokens : fcmTokens // ignore: cast_nullable_to_non_nullable
as List<String>,notificationsMuted: null == notificationsMuted ? _self.notificationsMuted : notificationsMuted // ignore: cast_nullable_to_non_nullable
as bool,likesToday: null == likesToday ? _self.likesToday : likesToday // ignore: cast_nullable_to_non_nullable
as int,likesResetAt: freezed == likesResetAt ? _self.likesResetAt : likesResetAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PrivateProfile].
extension PrivateProfilePatterns on PrivateProfile {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PrivateProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PrivateProfile() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PrivateProfile value)  $default,){
final _that = this;
switch (_that) {
case _PrivateProfile():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PrivateProfile value)?  $default,){
final _that = this;
switch (_that) {
case _PrivateProfile() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? phone, @TimestampConverter()  DateTime? dob, @GeoPointConverter()  GeoPoint? exactLocation,  List<String> fcmTokens,  bool notificationsMuted,  int likesToday, @TimestampConverter()  DateTime? likesResetAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PrivateProfile() when $default != null:
return $default(_that.phone,_that.dob,_that.exactLocation,_that.fcmTokens,_that.notificationsMuted,_that.likesToday,_that.likesResetAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? phone, @TimestampConverter()  DateTime? dob, @GeoPointConverter()  GeoPoint? exactLocation,  List<String> fcmTokens,  bool notificationsMuted,  int likesToday, @TimestampConverter()  DateTime? likesResetAt)  $default,) {final _that = this;
switch (_that) {
case _PrivateProfile():
return $default(_that.phone,_that.dob,_that.exactLocation,_that.fcmTokens,_that.notificationsMuted,_that.likesToday,_that.likesResetAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? phone, @TimestampConverter()  DateTime? dob, @GeoPointConverter()  GeoPoint? exactLocation,  List<String> fcmTokens,  bool notificationsMuted,  int likesToday, @TimestampConverter()  DateTime? likesResetAt)?  $default,) {final _that = this;
switch (_that) {
case _PrivateProfile() when $default != null:
return $default(_that.phone,_that.dob,_that.exactLocation,_that.fcmTokens,_that.notificationsMuted,_that.likesToday,_that.likesResetAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PrivateProfile extends PrivateProfile {
  const _PrivateProfile({this.phone, @TimestampConverter() this.dob, @GeoPointConverter() this.exactLocation,  List<String> fcmTokens = const <String>[], this.notificationsMuted = false, this.likesToday = 0, @TimestampConverter() this.likesResetAt}): _fcmTokens = fcmTokens,super._();
  factory _PrivateProfile.fromJson(Map<String, dynamic> json) => _$PrivateProfileFromJson(json);

@override final  String? phone;
@override@TimestampConverter() final  DateTime? dob;
@override@GeoPointConverter() final  GeoPoint? exactLocation;
 final  List<String> _fcmTokens;
@override@JsonKey() List<String> get fcmTokens {
  if (_fcmTokens is EqualUnmodifiableListView) return _fcmTokens;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fcmTokens);
}

/// True when the user has switched push notifications off in settings.
@override@JsonKey() final  bool notificationsMuted;
/// Likes sent since [likesResetAt]; maintained by the swipe Function.
@override@JsonKey() final  int likesToday;
@override@TimestampConverter() final  DateTime? likesResetAt;

/// Create a copy of PrivateProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PrivateProfileCopyWith<_PrivateProfile> get copyWith => __$PrivateProfileCopyWithImpl<_PrivateProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PrivateProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PrivateProfile&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.dob, dob) || other.dob == dob)&&(identical(other.exactLocation, exactLocation) || other.exactLocation == exactLocation)&&const DeepCollectionEquality().equals(other.fcmTokens, _fcmTokens)&&(identical(other.notificationsMuted, notificationsMuted) || other.notificationsMuted == notificationsMuted)&&(identical(other.likesToday, likesToday) || other.likesToday == likesToday)&&(identical(other.likesResetAt, likesResetAt) || other.likesResetAt == likesResetAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,phone,dob,exactLocation,const DeepCollectionEquality().hash(_fcmTokens),notificationsMuted,likesToday,likesResetAt);
}

@override
String toString() {
    return 'PrivateProfile(phone: $phone, dob: $dob, exactLocation: $exactLocation, fcmTokens: $fcmTokens, notificationsMuted: $notificationsMuted, likesToday: $likesToday, likesResetAt: $likesResetAt)';
}


}

/// @nodoc
abstract mixin class _$PrivateProfileCopyWith<$Res> implements $PrivateProfileCopyWith<$Res> {
  factory _$PrivateProfileCopyWith(_PrivateProfile value, $Res Function(_PrivateProfile) _then) = __$PrivateProfileCopyWithImpl;
@override @useResult
$Res call({
 String? phone,@TimestampConverter() DateTime? dob,@GeoPointConverter() GeoPoint? exactLocation, List<String> fcmTokens, bool notificationsMuted, int likesToday,@TimestampConverter() DateTime? likesResetAt
});




}
/// @nodoc
class __$PrivateProfileCopyWithImpl<$Res>
    implements _$PrivateProfileCopyWith<$Res> {
  __$PrivateProfileCopyWithImpl(this._self, this._then);

  final _PrivateProfile _self;
  final $Res Function(_PrivateProfile) _then;

/// Create a copy of PrivateProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phone = freezed,Object? dob = freezed,Object? exactLocation = freezed,Object? fcmTokens = null,Object? notificationsMuted = null,Object? likesToday = null,Object? likesResetAt = freezed,}) {
  return _then(_PrivateProfile(
phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,dob: freezed == dob ? _self.dob : dob // ignore: cast_nullable_to_non_nullable
as DateTime?,exactLocation: freezed == exactLocation ? _self.exactLocation : exactLocation // ignore: cast_nullable_to_non_nullable
as GeoPoint?,fcmTokens: null == fcmTokens ? _self._fcmTokens : fcmTokens // ignore: cast_nullable_to_non_nullable
as List<String>,notificationsMuted: null == notificationsMuted ? _self.notificationsMuted : notificationsMuted // ignore: cast_nullable_to_non_nullable
as bool,likesToday: null == likesToday ? _self.likesToday : likesToday // ignore: cast_nullable_to_non_nullable
as int,likesResetAt: freezed == likesResetAt ? _self.likesResetAt : likesResetAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
