// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'moderation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PhotoReview {

 String get id; String get uid; String get storagePath;/// Download URL that was removed from the profile; null if it was not there.
 String? get photoUrl; String get adult; String get violence; String get racy; PhotoReviewStatus get status; String? get handledBy;@TimestampConverter() DateTime? get createdAt;
/// Create a copy of PhotoReview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoReviewCopyWith<PhotoReview> get copyWith => _$PhotoReviewCopyWithImpl<PhotoReview>(this as PhotoReview, _$identity);

  /// Serializes this PhotoReview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PhotoReview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoReview&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.storagePath, _this.storagePath) || other.storagePath == _this.storagePath)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.adult, _this.adult) || other.adult == _this.adult)&&(identical(other.violence, _this.violence) || other.violence == _this.violence)&&(identical(other.racy, _this.racy) || other.racy == _this.racy)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.handledBy, _this.handledBy) || other.handledBy == _this.handledBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PhotoReview;
  return Object.hash(runtimeType,_this.id,_this.uid,_this.storagePath,_this.photoUrl,_this.adult,_this.violence,_this.racy,_this.status,_this.handledBy,_this.createdAt);
}

@override
String toString() {
  final _this = this as PhotoReview;
  return 'PhotoReview(id: ${_this.id}, uid: ${_this.uid}, storagePath: ${_this.storagePath}, photoUrl: ${_this.photoUrl}, adult: ${_this.adult}, violence: ${_this.violence}, racy: ${_this.racy}, status: ${_this.status}, handledBy: ${_this.handledBy}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PhotoReviewCopyWith<$Res>  {
  factory $PhotoReviewCopyWith(PhotoReview value, $Res Function(PhotoReview) _then) = _$PhotoReviewCopyWithImpl;
@useResult
$Res call({
 String id, String uid, String storagePath, String? photoUrl, String adult, String violence, String racy, PhotoReviewStatus status, String? handledBy,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class _$PhotoReviewCopyWithImpl<$Res>
    implements $PhotoReviewCopyWith<$Res> {
  _$PhotoReviewCopyWithImpl(this._self, this._then);

  final PhotoReview _self;
  final $Res Function(PhotoReview) _then;

/// Create a copy of PhotoReview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? uid = null,Object? storagePath = null,Object? photoUrl = freezed,Object? adult = null,Object? violence = null,Object? racy = null,Object? status = null,Object? handledBy = freezed,Object? createdAt = freezed,}) {
  return _then(PhotoReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,adult: null == adult ? _self.adult : adult // ignore: cast_nullable_to_non_nullable
as String,violence: null == violence ? _self.violence : violence // ignore: cast_nullable_to_non_nullable
as String,racy: null == racy ? _self.racy : racy // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PhotoReviewStatus,handledBy: freezed == handledBy ? _self.handledBy : handledBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PhotoReview].
extension PhotoReviewPatterns on PhotoReview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhotoReview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhotoReview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhotoReview value)  $default,){
final _that = this;
switch (_that) {
case _PhotoReview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhotoReview value)?  $default,){
final _that = this;
switch (_that) {
case _PhotoReview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String uid,  String storagePath,  String? photoUrl,  String adult,  String violence,  String racy,  PhotoReviewStatus status,  String? handledBy, @TimestampConverter()  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhotoReview() when $default != null:
return $default(_that.id,_that.uid,_that.storagePath,_that.photoUrl,_that.adult,_that.violence,_that.racy,_that.status,_that.handledBy,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String uid,  String storagePath,  String? photoUrl,  String adult,  String violence,  String racy,  PhotoReviewStatus status,  String? handledBy, @TimestampConverter()  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _PhotoReview():
return $default(_that.id,_that.uid,_that.storagePath,_that.photoUrl,_that.adult,_that.violence,_that.racy,_that.status,_that.handledBy,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String uid,  String storagePath,  String? photoUrl,  String adult,  String violence,  String racy,  PhotoReviewStatus status,  String? handledBy, @TimestampConverter()  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PhotoReview() when $default != null:
return $default(_that.id,_that.uid,_that.storagePath,_that.photoUrl,_that.adult,_that.violence,_that.racy,_that.status,_that.handledBy,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhotoReview extends PhotoReview {
  const _PhotoReview({this.id = '', required this.uid, required this.storagePath, this.photoUrl, this.adult = 'UNKNOWN', this.violence = 'UNKNOWN', this.racy = 'UNKNOWN', this.status = PhotoReviewStatus.pending, this.handledBy, @TimestampConverter() this.createdAt}): super._();
  factory _PhotoReview.fromJson(Map<String, dynamic> json) => _$PhotoReviewFromJson(json);

@override@JsonKey() final  String id;
@override final  String uid;
@override final  String storagePath;
/// Download URL that was removed from the profile; null if it was not there.
@override final  String? photoUrl;
@override@JsonKey() final  String adult;
@override@JsonKey() final  String violence;
@override@JsonKey() final  String racy;
@override@JsonKey() final  PhotoReviewStatus status;
@override final  String? handledBy;
@override@TimestampConverter() final  DateTime? createdAt;

/// Create a copy of PhotoReview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhotoReviewCopyWith<_PhotoReview> get copyWith => __$PhotoReviewCopyWithImpl<_PhotoReview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhotoReviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhotoReview&&(identical(other.id, id) || other.id == id)&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.storagePath, storagePath) || other.storagePath == storagePath)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.adult, adult) || other.adult == adult)&&(identical(other.violence, violence) || other.violence == violence)&&(identical(other.racy, racy) || other.racy == racy)&&(identical(other.status, status) || other.status == status)&&(identical(other.handledBy, handledBy) || other.handledBy == handledBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,uid,storagePath,photoUrl,adult,violence,racy,status,handledBy,createdAt);
}

@override
String toString() {
    return 'PhotoReview(id: $id, uid: $uid, storagePath: $storagePath, photoUrl: $photoUrl, adult: $adult, violence: $violence, racy: $racy, status: $status, handledBy: $handledBy, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PhotoReviewCopyWith<$Res> implements $PhotoReviewCopyWith<$Res> {
  factory _$PhotoReviewCopyWith(_PhotoReview value, $Res Function(_PhotoReview) _then) = __$PhotoReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, String uid, String storagePath, String? photoUrl, String adult, String violence, String racy, PhotoReviewStatus status, String? handledBy,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class __$PhotoReviewCopyWithImpl<$Res>
    implements _$PhotoReviewCopyWith<$Res> {
  __$PhotoReviewCopyWithImpl(this._self, this._then);

  final _PhotoReview _self;
  final $Res Function(_PhotoReview) _then;

/// Create a copy of PhotoReview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? uid = null,Object? storagePath = null,Object? photoUrl = freezed,Object? adult = null,Object? violence = null,Object? racy = null,Object? status = null,Object? handledBy = freezed,Object? createdAt = freezed,}) {
  return _then(_PhotoReview(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,storagePath: null == storagePath ? _self.storagePath : storagePath // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,adult: null == adult ? _self.adult : adult // ignore: cast_nullable_to_non_nullable
as String,violence: null == violence ? _self.violence : violence // ignore: cast_nullable_to_non_nullable
as String,racy: null == racy ? _self.racy : racy // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PhotoReviewStatus,handledBy: freezed == handledBy ? _self.handledBy : handledBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$Verification {

/// The uid of the user asking to be verified; it is the document id.
 String get uid; String get selfieUrl; VerificationStatus get status; String? get handledBy;@TimestampConverter() DateTime? get createdAt;
/// Create a copy of Verification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerificationCopyWith<Verification> get copyWith => _$VerificationCopyWithImpl<Verification>(this as Verification, _$identity);

  /// Serializes this Verification to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Verification;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Verification&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.selfieUrl, _this.selfieUrl) || other.selfieUrl == _this.selfieUrl)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.handledBy, _this.handledBy) || other.handledBy == _this.handledBy)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Verification;
  return Object.hash(runtimeType,_this.uid,_this.selfieUrl,_this.status,_this.handledBy,_this.createdAt);
}

@override
String toString() {
  final _this = this as Verification;
  return 'Verification(uid: ${_this.uid}, selfieUrl: ${_this.selfieUrl}, status: ${_this.status}, handledBy: ${_this.handledBy}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $VerificationCopyWith<$Res>  {
  factory $VerificationCopyWith(Verification value, $Res Function(Verification) _then) = _$VerificationCopyWithImpl;
@useResult
$Res call({
 String uid, String selfieUrl, VerificationStatus status, String? handledBy,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class _$VerificationCopyWithImpl<$Res>
    implements $VerificationCopyWith<$Res> {
  _$VerificationCopyWithImpl(this._self, this._then);

  final Verification _self;
  final $Res Function(Verification) _then;

/// Create a copy of Verification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? selfieUrl = null,Object? status = null,Object? handledBy = freezed,Object? createdAt = freezed,}) {
  return _then(Verification(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,selfieUrl: null == selfieUrl ? _self.selfieUrl : selfieUrl // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as VerificationStatus,handledBy: freezed == handledBy ? _self.handledBy : handledBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Verification].
extension VerificationPatterns on Verification {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Verification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Verification() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Verification value)  $default,){
final _that = this;
switch (_that) {
case _Verification():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Verification value)?  $default,){
final _that = this;
switch (_that) {
case _Verification() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String selfieUrl,  VerificationStatus status,  String? handledBy, @TimestampConverter()  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Verification() when $default != null:
return $default(_that.uid,_that.selfieUrl,_that.status,_that.handledBy,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String selfieUrl,  VerificationStatus status,  String? handledBy, @TimestampConverter()  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _Verification():
return $default(_that.uid,_that.selfieUrl,_that.status,_that.handledBy,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String selfieUrl,  VerificationStatus status,  String? handledBy, @TimestampConverter()  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Verification() when $default != null:
return $default(_that.uid,_that.selfieUrl,_that.status,_that.handledBy,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Verification extends Verification {
  const _Verification({this.uid = '', required this.selfieUrl, this.status = VerificationStatus.pending, this.handledBy, @TimestampConverter() this.createdAt}): super._();
  factory _Verification.fromJson(Map<String, dynamic> json) => _$VerificationFromJson(json);

/// The uid of the user asking to be verified; it is the document id.
@override@JsonKey() final  String uid;
@override final  String selfieUrl;
@override@JsonKey() final  VerificationStatus status;
@override final  String? handledBy;
@override@TimestampConverter() final  DateTime? createdAt;

/// Create a copy of Verification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerificationCopyWith<_Verification> get copyWith => __$VerificationCopyWithImpl<_Verification>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VerificationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Verification&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.selfieUrl, selfieUrl) || other.selfieUrl == selfieUrl)&&(identical(other.status, status) || other.status == status)&&(identical(other.handledBy, handledBy) || other.handledBy == handledBy)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,uid,selfieUrl,status,handledBy,createdAt);
}

@override
String toString() {
    return 'Verification(uid: $uid, selfieUrl: $selfieUrl, status: $status, handledBy: $handledBy, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$VerificationCopyWith<$Res> implements $VerificationCopyWith<$Res> {
  factory _$VerificationCopyWith(_Verification value, $Res Function(_Verification) _then) = __$VerificationCopyWithImpl;
@override @useResult
$Res call({
 String uid, String selfieUrl, VerificationStatus status, String? handledBy,@TimestampConverter() DateTime? createdAt
});




}
/// @nodoc
class __$VerificationCopyWithImpl<$Res>
    implements _$VerificationCopyWith<$Res> {
  __$VerificationCopyWithImpl(this._self, this._then);

  final _Verification _self;
  final $Res Function(_Verification) _then;

/// Create a copy of Verification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? selfieUrl = null,Object? status = null,Object? handledBy = freezed,Object? createdAt = freezed,}) {
  return _then(_Verification(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,selfieUrl: null == selfieUrl ? _self.selfieUrl : selfieUrl // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as VerificationStatus,handledBy: freezed == handledBy ? _self.handledBy : handledBy // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$AdminAccount {

 String get uid; String? get email; String get role; bool get disabled;
/// Create a copy of AdminAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminAccountCopyWith<AdminAccount> get copyWith => _$AdminAccountCopyWithImpl<AdminAccount>(this as AdminAccount, _$identity);

  /// Serializes this AdminAccount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminAccount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminAccount&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.disabled, _this.disabled) || other.disabled == _this.disabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminAccount;
  return Object.hash(runtimeType,_this.uid,_this.email,_this.role,_this.disabled);
}

@override
String toString() {
  final _this = this as AdminAccount;
  return 'AdminAccount(uid: ${_this.uid}, email: ${_this.email}, role: ${_this.role}, disabled: ${_this.disabled})';
}


}

/// @nodoc
abstract mixin class $AdminAccountCopyWith<$Res>  {
  factory $AdminAccountCopyWith(AdminAccount value, $Res Function(AdminAccount) _then) = _$AdminAccountCopyWithImpl;
@useResult
$Res call({
 String uid, String? email, String role, bool disabled
});




}
/// @nodoc
class _$AdminAccountCopyWithImpl<$Res>
    implements $AdminAccountCopyWith<$Res> {
  _$AdminAccountCopyWithImpl(this._self, this._then);

  final AdminAccount _self;
  final $Res Function(AdminAccount) _then;

/// Create a copy of AdminAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? email = freezed,Object? role = null,Object? disabled = null,}) {
  return _then(AdminAccount(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminAccount].
extension AdminAccountPatterns on AdminAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminAccount value)  $default,){
final _that = this;
switch (_that) {
case _AdminAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminAccount value)?  $default,){
final _that = this;
switch (_that) {
case _AdminAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String? email,  String role,  bool disabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminAccount() when $default != null:
return $default(_that.uid,_that.email,_that.role,_that.disabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String? email,  String role,  bool disabled)  $default,) {final _that = this;
switch (_that) {
case _AdminAccount():
return $default(_that.uid,_that.email,_that.role,_that.disabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String? email,  String role,  bool disabled)?  $default,) {final _that = this;
switch (_that) {
case _AdminAccount() when $default != null:
return $default(_that.uid,_that.email,_that.role,_that.disabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminAccount implements AdminAccount {
  const _AdminAccount({required this.uid, this.email, required this.role, this.disabled = false});
  factory _AdminAccount.fromJson(Map<String, dynamic> json) => _$AdminAccountFromJson(json);

@override final  String uid;
@override final  String? email;
@override final  String role;
@override@JsonKey() final  bool disabled;

/// Create a copy of AdminAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminAccountCopyWith<_AdminAccount> get copyWith => __$AdminAccountCopyWithImpl<_AdminAccount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminAccountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminAccount&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.disabled, disabled) || other.disabled == disabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,uid,email,role,disabled);
}

@override
String toString() {
    return 'AdminAccount(uid: $uid, email: $email, role: $role, disabled: $disabled)';
}


}

/// @nodoc
abstract mixin class _$AdminAccountCopyWith<$Res> implements $AdminAccountCopyWith<$Res> {
  factory _$AdminAccountCopyWith(_AdminAccount value, $Res Function(_AdminAccount) _then) = __$AdminAccountCopyWithImpl;
@override @useResult
$Res call({
 String uid, String? email, String role, bool disabled
});




}
/// @nodoc
class __$AdminAccountCopyWithImpl<$Res>
    implements _$AdminAccountCopyWith<$Res> {
  __$AdminAccountCopyWithImpl(this._self, this._then);

  final _AdminAccount _self;
  final $Res Function(_AdminAccount) _then;

/// Create a copy of AdminAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? email = freezed,Object? role = null,Object? disabled = null,}) {
  return _then(_AdminAccount(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,disabled: null == disabled ? _self.disabled : disabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$BroadcastResult {

 int get users; int get delivered; int get failed;
/// Create a copy of BroadcastResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BroadcastResultCopyWith<BroadcastResult> get copyWith => _$BroadcastResultCopyWithImpl<BroadcastResult>(this as BroadcastResult, _$identity);

  /// Serializes this BroadcastResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BroadcastResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BroadcastResult&&(identical(other.users, _this.users) || other.users == _this.users)&&(identical(other.delivered, _this.delivered) || other.delivered == _this.delivered)&&(identical(other.failed, _this.failed) || other.failed == _this.failed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BroadcastResult;
  return Object.hash(runtimeType,_this.users,_this.delivered,_this.failed);
}

@override
String toString() {
  final _this = this as BroadcastResult;
  return 'BroadcastResult(users: ${_this.users}, delivered: ${_this.delivered}, failed: ${_this.failed})';
}


}

/// @nodoc
abstract mixin class $BroadcastResultCopyWith<$Res>  {
  factory $BroadcastResultCopyWith(BroadcastResult value, $Res Function(BroadcastResult) _then) = _$BroadcastResultCopyWithImpl;
@useResult
$Res call({
 int users, int delivered, int failed
});




}
/// @nodoc
class _$BroadcastResultCopyWithImpl<$Res>
    implements $BroadcastResultCopyWith<$Res> {
  _$BroadcastResultCopyWithImpl(this._self, this._then);

  final BroadcastResult _self;
  final $Res Function(BroadcastResult) _then;

/// Create a copy of BroadcastResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? users = null,Object? delivered = null,Object? failed = null,}) {
  return _then(BroadcastResult(
users: null == users ? _self.users : users // ignore: cast_nullable_to_non_nullable
as int,delivered: null == delivered ? _self.delivered : delivered // ignore: cast_nullable_to_non_nullable
as int,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BroadcastResult].
extension BroadcastResultPatterns on BroadcastResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BroadcastResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BroadcastResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BroadcastResult value)  $default,){
final _that = this;
switch (_that) {
case _BroadcastResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BroadcastResult value)?  $default,){
final _that = this;
switch (_that) {
case _BroadcastResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int users,  int delivered,  int failed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BroadcastResult() when $default != null:
return $default(_that.users,_that.delivered,_that.failed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int users,  int delivered,  int failed)  $default,) {final _that = this;
switch (_that) {
case _BroadcastResult():
return $default(_that.users,_that.delivered,_that.failed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int users,  int delivered,  int failed)?  $default,) {final _that = this;
switch (_that) {
case _BroadcastResult() when $default != null:
return $default(_that.users,_that.delivered,_that.failed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BroadcastResult implements BroadcastResult {
  const _BroadcastResult({this.users = 0, this.delivered = 0, this.failed = 0});
  factory _BroadcastResult.fromJson(Map<String, dynamic> json) => _$BroadcastResultFromJson(json);

@override@JsonKey() final  int users;
@override@JsonKey() final  int delivered;
@override@JsonKey() final  int failed;

/// Create a copy of BroadcastResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BroadcastResultCopyWith<_BroadcastResult> get copyWith => __$BroadcastResultCopyWithImpl<_BroadcastResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BroadcastResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BroadcastResult&&(identical(other.users, users) || other.users == users)&&(identical(other.delivered, delivered) || other.delivered == delivered)&&(identical(other.failed, failed) || other.failed == failed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,users,delivered,failed);
}

@override
String toString() {
    return 'BroadcastResult(users: $users, delivered: $delivered, failed: $failed)';
}


}

/// @nodoc
abstract mixin class _$BroadcastResultCopyWith<$Res> implements $BroadcastResultCopyWith<$Res> {
  factory _$BroadcastResultCopyWith(_BroadcastResult value, $Res Function(_BroadcastResult) _then) = __$BroadcastResultCopyWithImpl;
@override @useResult
$Res call({
 int users, int delivered, int failed
});




}
/// @nodoc
class __$BroadcastResultCopyWithImpl<$Res>
    implements _$BroadcastResultCopyWith<$Res> {
  __$BroadcastResultCopyWithImpl(this._self, this._then);

  final _BroadcastResult _self;
  final $Res Function(_BroadcastResult) _then;

/// Create a copy of BroadcastResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? users = null,Object? delivered = null,Object? failed = null,}) {
  return _then(_BroadcastResult(
users: null == users ? _self.users : users // ignore: cast_nullable_to_non_nullable
as int,delivered: null == delivered ? _self.delivered : delivered // ignore: cast_nullable_to_non_nullable
as int,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
