// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AdminSettings {

/// Likes a free user may send per 24 hours; enforced by the swipe Function.
 int get dailyLikeLimit; int get minAge; List<String> get bannedWords;/// Oldest app version allowed to run, e.g. "1.0.0". Empty means no gate.
 String get minAppVersion;
/// Create a copy of AdminSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminSettingsCopyWith<AdminSettings> get copyWith => _$AdminSettingsCopyWithImpl<AdminSettings>(this as AdminSettings, _$identity);

  /// Serializes this AdminSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AdminSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminSettings&&(identical(other.dailyLikeLimit, _this.dailyLikeLimit) || other.dailyLikeLimit == _this.dailyLikeLimit)&&(identical(other.minAge, _this.minAge) || other.minAge == _this.minAge)&&const DeepCollectionEquality().equals(other.bannedWords, _this.bannedWords)&&(identical(other.minAppVersion, _this.minAppVersion) || other.minAppVersion == _this.minAppVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AdminSettings;
  return Object.hash(runtimeType,_this.dailyLikeLimit,_this.minAge,const DeepCollectionEquality().hash(_this.bannedWords),_this.minAppVersion);
}

@override
String toString() {
  final _this = this as AdminSettings;
  return 'AdminSettings(dailyLikeLimit: ${_this.dailyLikeLimit}, minAge: ${_this.minAge}, bannedWords: ${_this.bannedWords}, minAppVersion: ${_this.minAppVersion})';
}


}

/// @nodoc
abstract mixin class $AdminSettingsCopyWith<$Res>  {
  factory $AdminSettingsCopyWith(AdminSettings value, $Res Function(AdminSettings) _then) = _$AdminSettingsCopyWithImpl;
@useResult
$Res call({
 int dailyLikeLimit, int minAge, List<String> bannedWords, String minAppVersion
});




}
/// @nodoc
class _$AdminSettingsCopyWithImpl<$Res>
    implements $AdminSettingsCopyWith<$Res> {
  _$AdminSettingsCopyWithImpl(this._self, this._then);

  final AdminSettings _self;
  final $Res Function(AdminSettings) _then;

/// Create a copy of AdminSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? dailyLikeLimit = null,Object? minAge = null,Object? bannedWords = null,Object? minAppVersion = null,}) {
  return _then(AdminSettings(
dailyLikeLimit: null == dailyLikeLimit ? _self.dailyLikeLimit : dailyLikeLimit // ignore: cast_nullable_to_non_nullable
as int,minAge: null == minAge ? _self.minAge : minAge // ignore: cast_nullable_to_non_nullable
as int,bannedWords: null == bannedWords ? _self.bannedWords : bannedWords // ignore: cast_nullable_to_non_nullable
as List<String>,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminSettings].
extension AdminSettingsPatterns on AdminSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminSettings value)  $default,){
final _that = this;
switch (_that) {
case _AdminSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AdminSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int dailyLikeLimit,  int minAge,  List<String> bannedWords,  String minAppVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminSettings() when $default != null:
return $default(_that.dailyLikeLimit,_that.minAge,_that.bannedWords,_that.minAppVersion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int dailyLikeLimit,  int minAge,  List<String> bannedWords,  String minAppVersion)  $default,) {final _that = this;
switch (_that) {
case _AdminSettings():
return $default(_that.dailyLikeLimit,_that.minAge,_that.bannedWords,_that.minAppVersion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int dailyLikeLimit,  int minAge,  List<String> bannedWords,  String minAppVersion)?  $default,) {final _that = this;
switch (_that) {
case _AdminSettings() when $default != null:
return $default(_that.dailyLikeLimit,_that.minAge,_that.bannedWords,_that.minAppVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AdminSettings implements AdminSettings {
  const _AdminSettings({this.dailyLikeLimit = 50, this.minAge = 18,  List<String> bannedWords = const <String>[], this.minAppVersion = ''}): _bannedWords = bannedWords;
  factory _AdminSettings.fromJson(Map<String, dynamic> json) => _$AdminSettingsFromJson(json);

/// Likes a free user may send per 24 hours; enforced by the swipe Function.
@override@JsonKey() final  int dailyLikeLimit;
@override@JsonKey() final  int minAge;
 final  List<String> _bannedWords;
@override@JsonKey() List<String> get bannedWords {
  if (_bannedWords is EqualUnmodifiableListView) return _bannedWords;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_bannedWords);
}

/// Oldest app version allowed to run, e.g. "1.0.0". Empty means no gate.
@override@JsonKey() final  String minAppVersion;

/// Create a copy of AdminSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminSettingsCopyWith<_AdminSettings> get copyWith => __$AdminSettingsCopyWithImpl<_AdminSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AdminSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminSettings&&(identical(other.dailyLikeLimit, dailyLikeLimit) || other.dailyLikeLimit == dailyLikeLimit)&&(identical(other.minAge, minAge) || other.minAge == minAge)&&const DeepCollectionEquality().equals(other.bannedWords, _bannedWords)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,dailyLikeLimit,minAge,const DeepCollectionEquality().hash(_bannedWords),minAppVersion);
}

@override
String toString() {
    return 'AdminSettings(dailyLikeLimit: $dailyLikeLimit, minAge: $minAge, bannedWords: $bannedWords, minAppVersion: $minAppVersion)';
}


}

/// @nodoc
abstract mixin class _$AdminSettingsCopyWith<$Res> implements $AdminSettingsCopyWith<$Res> {
  factory _$AdminSettingsCopyWith(_AdminSettings value, $Res Function(_AdminSettings) _then) = __$AdminSettingsCopyWithImpl;
@override @useResult
$Res call({
 int dailyLikeLimit, int minAge, List<String> bannedWords, String minAppVersion
});




}
/// @nodoc
class __$AdminSettingsCopyWithImpl<$Res>
    implements _$AdminSettingsCopyWith<$Res> {
  __$AdminSettingsCopyWithImpl(this._self, this._then);

  final _AdminSettings _self;
  final $Res Function(_AdminSettings) _then;

/// Create a copy of AdminSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? dailyLikeLimit = null,Object? minAge = null,Object? bannedWords = null,Object? minAppVersion = null,}) {
  return _then(_AdminSettings(
dailyLikeLimit: null == dailyLikeLimit ? _self.dailyLikeLimit : dailyLikeLimit // ignore: cast_nullable_to_non_nullable
as int,minAge: null == minAge ? _self.minAge : minAge // ignore: cast_nullable_to_non_nullable
as int,bannedWords: null == bannedWords ? _self._bannedWords : bannedWords // ignore: cast_nullable_to_non_nullable
as List<String>,minAppVersion: null == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
