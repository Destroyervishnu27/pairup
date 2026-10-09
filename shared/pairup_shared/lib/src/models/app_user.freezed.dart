// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AgeRange {

 int get min; int get max;
/// Create a copy of AgeRange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AgeRangeCopyWith<AgeRange> get copyWith => _$AgeRangeCopyWithImpl<AgeRange>(this as AgeRange, _$identity);

  /// Serializes this AgeRange to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AgeRange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AgeRange&&(identical(other.min, _this.min) || other.min == _this.min)&&(identical(other.max, _this.max) || other.max == _this.max));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AgeRange;
  return Object.hash(runtimeType,_this.min,_this.max);
}

@override
String toString() {
  final _this = this as AgeRange;
  return 'AgeRange(min: ${_this.min}, max: ${_this.max})';
}


}

/// @nodoc
abstract mixin class $AgeRangeCopyWith<$Res>  {
  factory $AgeRangeCopyWith(AgeRange value, $Res Function(AgeRange) _then) = _$AgeRangeCopyWithImpl;
@useResult
$Res call({
 int min, int max
});




}
/// @nodoc
class _$AgeRangeCopyWithImpl<$Res>
    implements $AgeRangeCopyWith<$Res> {
  _$AgeRangeCopyWithImpl(this._self, this._then);

  final AgeRange _self;
  final $Res Function(AgeRange) _then;

/// Create a copy of AgeRange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? min = null,Object? max = null,}) {
  return _then(AgeRange(
min: null == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as int,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AgeRange].
extension AgeRangePatterns on AgeRange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AgeRange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AgeRange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AgeRange value)  $default,){
final _that = this;
switch (_that) {
case _AgeRange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AgeRange value)?  $default,){
final _that = this;
switch (_that) {
case _AgeRange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int min,  int max)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AgeRange() when $default != null:
return $default(_that.min,_that.max);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int min,  int max)  $default,) {final _that = this;
switch (_that) {
case _AgeRange():
return $default(_that.min,_that.max);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int min,  int max)?  $default,) {final _that = this;
switch (_that) {
case _AgeRange() when $default != null:
return $default(_that.min,_that.max);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AgeRange implements AgeRange {
  const _AgeRange({this.min = 18, this.max = 35});
  factory _AgeRange.fromJson(Map<String, dynamic> json) => _$AgeRangeFromJson(json);

@override@JsonKey() final  int min;
@override@JsonKey() final  int max;

/// Create a copy of AgeRange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AgeRangeCopyWith<_AgeRange> get copyWith => __$AgeRangeCopyWithImpl<_AgeRange>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AgeRangeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AgeRange&&(identical(other.min, min) || other.min == min)&&(identical(other.max, max) || other.max == max));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,min,max);
}

@override
String toString() {
    return 'AgeRange(min: $min, max: $max)';
}


}

/// @nodoc
abstract mixin class _$AgeRangeCopyWith<$Res> implements $AgeRangeCopyWith<$Res> {
  factory _$AgeRangeCopyWith(_AgeRange value, $Res Function(_AgeRange) _then) = __$AgeRangeCopyWithImpl;
@override @useResult
$Res call({
 int min, int max
});




}
/// @nodoc
class __$AgeRangeCopyWithImpl<$Res>
    implements _$AgeRangeCopyWith<$Res> {
  __$AgeRangeCopyWithImpl(this._self, this._then);

  final _AgeRange _self;
  final $Res Function(_AgeRange) _then;

/// Create a copy of AgeRange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? min = null,Object? max = null,}) {
  return _then(_AgeRange(
min: null == min ? _self.min : min // ignore: cast_nullable_to_non_nullable
as int,max: null == max ? _self.max : max // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$AppUser {

/// The uid; it is the document id and is not stored inside the document.
 String get id; String get name;/// Stored (not computed) so discovery queries stay cheap; a Function keeps it
/// in step with the DOB.
 int get age; Gender? get gender; List<Gender> get interestedIn; String get bio; List<String> get interests;/// Photo download URLs; the first one is the primary photo.
 List<String> get photos; String? get job; String? get city; String? get geohash;/// Approximate position used for distance; never shown to other users.
@GeoPointConverter() GeoPoint? get geopoint; AgeRange get ageRange; int get maxDistanceKm; bool get profileComplete;/// False while the account is paused; paused users are hidden from Discover.
 bool get isActive; bool get isVerified; bool get isBanned;@TimestampConverter() DateTime? get lastActive;@TimestampConverter() DateTime? get createdAt;
/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppUserCopyWith<AppUser> get copyWith => _$AppUserCopyWithImpl<AppUser>(this as AppUser, _$identity);

  /// Serializes this AppUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppUser&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&const DeepCollectionEquality().equals(other.interestedIn, _this.interestedIn)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&const DeepCollectionEquality().equals(other.interests, _this.interests)&&const DeepCollectionEquality().equals(other.photos, _this.photos)&&(identical(other.job, _this.job) || other.job == _this.job)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.geohash, _this.geohash) || other.geohash == _this.geohash)&&(identical(other.geopoint, _this.geopoint) || other.geopoint == _this.geopoint)&&(identical(other.ageRange, _this.ageRange) || other.ageRange == _this.ageRange)&&(identical(other.maxDistanceKm, _this.maxDistanceKm) || other.maxDistanceKm == _this.maxDistanceKm)&&(identical(other.profileComplete, _this.profileComplete) || other.profileComplete == _this.profileComplete)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.isVerified, _this.isVerified) || other.isVerified == _this.isVerified)&&(identical(other.isBanned, _this.isBanned) || other.isBanned == _this.isBanned)&&(identical(other.lastActive, _this.lastActive) || other.lastActive == _this.lastActive)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppUser;
  return Object.hashAll([runtimeType,_this.id,_this.name,_this.age,_this.gender,const DeepCollectionEquality().hash(_this.interestedIn),_this.bio,const DeepCollectionEquality().hash(_this.interests),const DeepCollectionEquality().hash(_this.photos),_this.job,_this.city,_this.geohash,_this.geopoint,_this.ageRange,_this.maxDistanceKm,_this.profileComplete,_this.isActive,_this.isVerified,_this.isBanned,_this.lastActive,_this.createdAt]);
}

@override
String toString() {
  final _this = this as AppUser;
  return 'AppUser(id: ${_this.id}, name: ${_this.name}, age: ${_this.age}, gender: ${_this.gender}, interestedIn: ${_this.interestedIn}, bio: ${_this.bio}, interests: ${_this.interests}, photos: ${_this.photos}, job: ${_this.job}, city: ${_this.city}, geohash: ${_this.geohash}, geopoint: ${_this.geopoint}, ageRange: ${_this.ageRange}, maxDistanceKm: ${_this.maxDistanceKm}, profileComplete: ${_this.profileComplete}, isActive: ${_this.isActive}, isVerified: ${_this.isVerified}, isBanned: ${_this.isBanned}, lastActive: ${_this.lastActive}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $AppUserCopyWith<$Res>  {
  factory $AppUserCopyWith(AppUser value, $Res Function(AppUser) _then) = _$AppUserCopyWithImpl;
@useResult
$Res call({
 String id, String name, int age, Gender? gender, List<Gender> interestedIn, String bio, List<String> interests, List<String> photos, String? job, String? city, String? geohash,@GeoPointConverter() GeoPoint? geopoint, AgeRange ageRange, int maxDistanceKm, bool profileComplete, bool isActive, bool isVerified, bool isBanned,@TimestampConverter() DateTime? lastActive,@TimestampConverter() DateTime? createdAt
});


$AgeRangeCopyWith<$Res> get ageRange;

}
/// @nodoc
class _$AppUserCopyWithImpl<$Res>
    implements $AppUserCopyWith<$Res> {
  _$AppUserCopyWithImpl(this._self, this._then);

  final AppUser _self;
  final $Res Function(AppUser) _then;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? age = null,Object? gender = freezed,Object? interestedIn = null,Object? bio = null,Object? interests = null,Object? photos = null,Object? job = freezed,Object? city = freezed,Object? geohash = freezed,Object? geopoint = freezed,Object? ageRange = null,Object? maxDistanceKm = null,Object? profileComplete = null,Object? isActive = null,Object? isVerified = null,Object? isBanned = null,Object? lastActive = freezed,Object? createdAt = freezed,}) {
  return _then(AppUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,interestedIn: null == interestedIn ? _self.interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<Gender>,bio: null == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String,interests: null == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self.photos : photos // ignore: cast_nullable_to_non_nullable
as List<String>,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,geohash: freezed == geohash ? _self.geohash : geohash // ignore: cast_nullable_to_non_nullable
as String?,geopoint: freezed == geopoint ? _self.geopoint : geopoint // ignore: cast_nullable_to_non_nullable
as GeoPoint?,ageRange: null == ageRange ? _self.ageRange : ageRange // ignore: cast_nullable_to_non_nullable
as AgeRange,maxDistanceKm: null == maxDistanceKm ? _self.maxDistanceKm : maxDistanceKm // ignore: cast_nullable_to_non_nullable
as int,profileComplete: null == profileComplete ? _self.profileComplete : profileComplete // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isVerified: null == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool,isBanned: null == isBanned ? _self.isBanned : isBanned // ignore: cast_nullable_to_non_nullable
as bool,lastActive: freezed == lastActive ? _self.lastActive : lastActive // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgeRangeCopyWith<$Res> get ageRange {
  
  return $AgeRangeCopyWith<$Res>(_self.ageRange, (value) {
    return _then(_self.copyWith(ageRange: value));
  });
}
}


/// Adds pattern-matching-related methods to [AppUser].
extension AppUserPatterns on AppUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppUser value)  $default,){
final _that = this;
switch (_that) {
case _AppUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppUser value)?  $default,){
final _that = this;
switch (_that) {
case _AppUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int age,  Gender? gender,  List<Gender> interestedIn,  String bio,  List<String> interests,  List<String> photos,  String? job,  String? city,  String? geohash, @GeoPointConverter()  GeoPoint? geopoint,  AgeRange ageRange,  int maxDistanceKm,  bool profileComplete,  bool isActive,  bool isVerified,  bool isBanned, @TimestampConverter()  DateTime? lastActive, @TimestampConverter()  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppUser() when $default != null:
return $default(_that.id,_that.name,_that.age,_that.gender,_that.interestedIn,_that.bio,_that.interests,_that.photos,_that.job,_that.city,_that.geohash,_that.geopoint,_that.ageRange,_that.maxDistanceKm,_that.profileComplete,_that.isActive,_that.isVerified,_that.isBanned,_that.lastActive,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int age,  Gender? gender,  List<Gender> interestedIn,  String bio,  List<String> interests,  List<String> photos,  String? job,  String? city,  String? geohash, @GeoPointConverter()  GeoPoint? geopoint,  AgeRange ageRange,  int maxDistanceKm,  bool profileComplete,  bool isActive,  bool isVerified,  bool isBanned, @TimestampConverter()  DateTime? lastActive, @TimestampConverter()  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _AppUser():
return $default(_that.id,_that.name,_that.age,_that.gender,_that.interestedIn,_that.bio,_that.interests,_that.photos,_that.job,_that.city,_that.geohash,_that.geopoint,_that.ageRange,_that.maxDistanceKm,_that.profileComplete,_that.isActive,_that.isVerified,_that.isBanned,_that.lastActive,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int age,  Gender? gender,  List<Gender> interestedIn,  String bio,  List<String> interests,  List<String> photos,  String? job,  String? city,  String? geohash, @GeoPointConverter()  GeoPoint? geopoint,  AgeRange ageRange,  int maxDistanceKm,  bool profileComplete,  bool isActive,  bool isVerified,  bool isBanned, @TimestampConverter()  DateTime? lastActive, @TimestampConverter()  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _AppUser() when $default != null:
return $default(_that.id,_that.name,_that.age,_that.gender,_that.interestedIn,_that.bio,_that.interests,_that.photos,_that.job,_that.city,_that.geohash,_that.geopoint,_that.ageRange,_that.maxDistanceKm,_that.profileComplete,_that.isActive,_that.isVerified,_that.isBanned,_that.lastActive,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppUser extends AppUser {
  const _AppUser({this.id = '', this.name = '', this.age = 0, this.gender,  List<Gender> interestedIn = const <Gender>[], this.bio = '',  List<String> interests = const <String>[],  List<String> photos = const <String>[], this.job, this.city, this.geohash, @GeoPointConverter() this.geopoint, this.ageRange = const AgeRange(), this.maxDistanceKm = 50, this.profileComplete = false, this.isActive = true, this.isVerified = false, this.isBanned = false, @TimestampConverter() this.lastActive, @TimestampConverter() this.createdAt}): _interestedIn = interestedIn,_interests = interests,_photos = photos,super._();
  factory _AppUser.fromJson(Map<String, dynamic> json) => _$AppUserFromJson(json);

/// The uid; it is the document id and is not stored inside the document.
@override@JsonKey() final  String id;
@override@JsonKey() final  String name;
/// Stored (not computed) so discovery queries stay cheap; a Function keeps it
/// in step with the DOB.
@override@JsonKey() final  int age;
@override final  Gender? gender;
 final  List<Gender> _interestedIn;
@override@JsonKey() List<Gender> get interestedIn {
  if (_interestedIn is EqualUnmodifiableListView) return _interestedIn;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interestedIn);
}

@override@JsonKey() final  String bio;
 final  List<String> _interests;
@override@JsonKey() List<String> get interests {
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interests);
}

/// Photo download URLs; the first one is the primary photo.
 final  List<String> _photos;
/// Photo download URLs; the first one is the primary photo.
@override@JsonKey() List<String> get photos {
  if (_photos is EqualUnmodifiableListView) return _photos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photos);
}

@override final  String? job;
@override final  String? city;
@override final  String? geohash;
/// Approximate position used for distance; never shown to other users.
@override@GeoPointConverter() final  GeoPoint? geopoint;
@override@JsonKey() final  AgeRange ageRange;
@override@JsonKey() final  int maxDistanceKm;
@override@JsonKey() final  bool profileComplete;
/// False while the account is paused; paused users are hidden from Discover.
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  bool isVerified;
@override@JsonKey() final  bool isBanned;
@override@TimestampConverter() final  DateTime? lastActive;
@override@TimestampConverter() final  DateTime? createdAt;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppUserCopyWith<_AppUser> get copyWith => __$AppUserCopyWithImpl<_AppUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppUserToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppUser&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.age, age) || other.age == age)&&(identical(other.gender, gender) || other.gender == gender)&&const DeepCollectionEquality().equals(other.interestedIn, _interestedIn)&&(identical(other.bio, bio) || other.bio == bio)&&const DeepCollectionEquality().equals(other.interests, _interests)&&const DeepCollectionEquality().equals(other.photos, _photos)&&(identical(other.job, job) || other.job == job)&&(identical(other.city, city) || other.city == city)&&(identical(other.geohash, geohash) || other.geohash == geohash)&&(identical(other.geopoint, geopoint) || other.geopoint == geopoint)&&(identical(other.ageRange, ageRange) || other.ageRange == ageRange)&&(identical(other.maxDistanceKm, maxDistanceKm) || other.maxDistanceKm == maxDistanceKm)&&(identical(other.profileComplete, profileComplete) || other.profileComplete == profileComplete)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.isVerified, isVerified) || other.isVerified == isVerified)&&(identical(other.isBanned, isBanned) || other.isBanned == isBanned)&&(identical(other.lastActive, lastActive) || other.lastActive == lastActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,name,age,gender,const DeepCollectionEquality().hash(_interestedIn),bio,const DeepCollectionEquality().hash(_interests),const DeepCollectionEquality().hash(_photos),job,city,geohash,geopoint,ageRange,maxDistanceKm,profileComplete,isActive,isVerified,isBanned,lastActive,createdAt]);
}

@override
String toString() {
    return 'AppUser(id: $id, name: $name, age: $age, gender: $gender, interestedIn: $interestedIn, bio: $bio, interests: $interests, photos: $photos, job: $job, city: $city, geohash: $geohash, geopoint: $geopoint, ageRange: $ageRange, maxDistanceKm: $maxDistanceKm, profileComplete: $profileComplete, isActive: $isActive, isVerified: $isVerified, isBanned: $isBanned, lastActive: $lastActive, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$AppUserCopyWith<$Res> implements $AppUserCopyWith<$Res> {
  factory _$AppUserCopyWith(_AppUser value, $Res Function(_AppUser) _then) = __$AppUserCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int age, Gender? gender, List<Gender> interestedIn, String bio, List<String> interests, List<String> photos, String? job, String? city, String? geohash,@GeoPointConverter() GeoPoint? geopoint, AgeRange ageRange, int maxDistanceKm, bool profileComplete, bool isActive, bool isVerified, bool isBanned,@TimestampConverter() DateTime? lastActive,@TimestampConverter() DateTime? createdAt
});


@override $AgeRangeCopyWith<$Res> get ageRange;

}
/// @nodoc
class __$AppUserCopyWithImpl<$Res>
    implements _$AppUserCopyWith<$Res> {
  __$AppUserCopyWithImpl(this._self, this._then);

  final _AppUser _self;
  final $Res Function(_AppUser) _then;

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? age = null,Object? gender = freezed,Object? interestedIn = null,Object? bio = null,Object? interests = null,Object? photos = null,Object? job = freezed,Object? city = freezed,Object? geohash = freezed,Object? geopoint = freezed,Object? ageRange = null,Object? maxDistanceKm = null,Object? profileComplete = null,Object? isActive = null,Object? isVerified = null,Object? isBanned = null,Object? lastActive = freezed,Object? createdAt = freezed,}) {
  return _then(_AppUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as Gender?,interestedIn: null == interestedIn ? _self._interestedIn : interestedIn // ignore: cast_nullable_to_non_nullable
as List<Gender>,bio: null == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String,interests: null == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,photos: null == photos ? _self._photos : photos // ignore: cast_nullable_to_non_nullable
as List<String>,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,geohash: freezed == geohash ? _self.geohash : geohash // ignore: cast_nullable_to_non_nullable
as String?,geopoint: freezed == geopoint ? _self.geopoint : geopoint // ignore: cast_nullable_to_non_nullable
as GeoPoint?,ageRange: null == ageRange ? _self.ageRange : ageRange // ignore: cast_nullable_to_non_nullable
as AgeRange,maxDistanceKm: null == maxDistanceKm ? _self.maxDistanceKm : maxDistanceKm // ignore: cast_nullable_to_non_nullable
as int,profileComplete: null == profileComplete ? _self.profileComplete : profileComplete // ignore: cast_nullable_to_non_nullable
as bool,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,isVerified: null == isVerified ? _self.isVerified : isVerified // ignore: cast_nullable_to_non_nullable
as bool,isBanned: null == isBanned ? _self.isBanned : isBanned // ignore: cast_nullable_to_non_nullable
as bool,lastActive: freezed == lastActive ? _self.lastActive : lastActive // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AppUser
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AgeRangeCopyWith<$Res> get ageRange {
  
  return $AgeRangeCopyWith<$Res>(_self.ageRange, (value) {
    return _then(_self.copyWith(ageRange: value));
  });
}
}

// dart format on
