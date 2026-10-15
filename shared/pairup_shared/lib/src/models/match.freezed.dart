// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Match {

 String get id;/// The two uids, sorted.
 List<String> get users;@TimestampConverter() DateTime? get createdAt;/// Null until the first message is sent.
 String? get lastMessage;/// Time of the last message; the match Function sets it to [createdAt] at
/// first so new matches sort correctly in the list.
@TimestampConverter() DateTime? get lastMessageAt;/// Unread message count per uid.
 Map<String, int> get unread;/// False after an unmatch; the chat is hidden for both users.
 bool get isActive;/// When each uid last typed.
@TimestampConverter() Map<String, DateTime> get typing;/// When each uid deleted the chat for themselves. Messages up to then are
/// hidden for that uid only; a newer message brings the chat back.
@TimestampConverter() Map<String, DateTime> get clearedAt;
/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchCopyWith<Match> get copyWith => _$MatchCopyWithImpl<Match>(this as Match, _$identity);

  /// Serializes this Match to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Match;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Match&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.users, _this.users)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.lastMessage, _this.lastMessage) || other.lastMessage == _this.lastMessage)&&(identical(other.lastMessageAt, _this.lastMessageAt) || other.lastMessageAt == _this.lastMessageAt)&&const DeepCollectionEquality().equals(other.unread, _this.unread)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&const DeepCollectionEquality().equals(other.typing, _this.typing)&&const DeepCollectionEquality().equals(other.clearedAt, _this.clearedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Match;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.users),_this.createdAt,_this.lastMessage,_this.lastMessageAt,const DeepCollectionEquality().hash(_this.unread),_this.isActive,const DeepCollectionEquality().hash(_this.typing),const DeepCollectionEquality().hash(_this.clearedAt));
}

@override
String toString() {
  final _this = this as Match;
  return 'Match(id: ${_this.id}, users: ${_this.users}, createdAt: ${_this.createdAt}, lastMessage: ${_this.lastMessage}, lastMessageAt: ${_this.lastMessageAt}, unread: ${_this.unread}, isActive: ${_this.isActive}, typing: ${_this.typing}, clearedAt: ${_this.clearedAt})';
}


}

/// @nodoc
abstract mixin class $MatchCopyWith<$Res>  {
  factory $MatchCopyWith(Match value, $Res Function(Match) _then) = _$MatchCopyWithImpl;
@useResult
$Res call({
 String id, List<String> users,@TimestampConverter() DateTime? createdAt, String? lastMessage,@TimestampConverter() DateTime? lastMessageAt, Map<String, int> unread, bool isActive,@TimestampConverter() Map<String, DateTime> typing,@TimestampConverter() Map<String, DateTime> clearedAt
});




}
/// @nodoc
class _$MatchCopyWithImpl<$Res>
    implements $MatchCopyWith<$Res> {
  _$MatchCopyWithImpl(this._self, this._then);

  final Match _self;
  final $Res Function(Match) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? users = null,Object? createdAt = freezed,Object? lastMessage = freezed,Object? lastMessageAt = freezed,Object? unread = null,Object? isActive = null,Object? typing = null,Object? clearedAt = null,}) {
  return _then(Match(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,users: null == users ? _self.users : users // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as String?,lastMessageAt: freezed == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unread: null == unread ? _self.unread : unread // ignore: cast_nullable_to_non_nullable
as Map<String, int>,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,typing: null == typing ? _self.typing : typing // ignore: cast_nullable_to_non_nullable
as Map<String, DateTime>,clearedAt: null == clearedAt ? _self.clearedAt : clearedAt // ignore: cast_nullable_to_non_nullable
as Map<String, DateTime>,
  ));
}

}


/// Adds pattern-matching-related methods to [Match].
extension MatchPatterns on Match {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Match value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Match() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Match value)  $default,){
final _that = this;
switch (_that) {
case _Match():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Match value)?  $default,){
final _that = this;
switch (_that) {
case _Match() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  List<String> users, @TimestampConverter()  DateTime? createdAt,  String? lastMessage, @TimestampConverter()  DateTime? lastMessageAt,  Map<String, int> unread,  bool isActive, @TimestampConverter()  Map<String, DateTime> typing, @TimestampConverter()  Map<String, DateTime> clearedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Match() when $default != null:
return $default(_that.id,_that.users,_that.createdAt,_that.lastMessage,_that.lastMessageAt,_that.unread,_that.isActive,_that.typing,_that.clearedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  List<String> users, @TimestampConverter()  DateTime? createdAt,  String? lastMessage, @TimestampConverter()  DateTime? lastMessageAt,  Map<String, int> unread,  bool isActive, @TimestampConverter()  Map<String, DateTime> typing, @TimestampConverter()  Map<String, DateTime> clearedAt)  $default,) {final _that = this;
switch (_that) {
case _Match():
return $default(_that.id,_that.users,_that.createdAt,_that.lastMessage,_that.lastMessageAt,_that.unread,_that.isActive,_that.typing,_that.clearedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  List<String> users, @TimestampConverter()  DateTime? createdAt,  String? lastMessage, @TimestampConverter()  DateTime? lastMessageAt,  Map<String, int> unread,  bool isActive, @TimestampConverter()  Map<String, DateTime> typing, @TimestampConverter()  Map<String, DateTime> clearedAt)?  $default,) {final _that = this;
switch (_that) {
case _Match() when $default != null:
return $default(_that.id,_that.users,_that.createdAt,_that.lastMessage,_that.lastMessageAt,_that.unread,_that.isActive,_that.typing,_that.clearedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Match extends Match {
  const _Match({this.id = '',  List<String> users = const <String>[], @TimestampConverter() this.createdAt, this.lastMessage, @TimestampConverter() this.lastMessageAt,  Map<String, int> unread = const <String, int>{}, this.isActive = true, @TimestampConverter()  Map<String, DateTime> typing = const <String, DateTime>{}, @TimestampConverter()  Map<String, DateTime> clearedAt = const <String, DateTime>{}}): _users = users,_unread = unread,_typing = typing,_clearedAt = clearedAt,super._();
  factory _Match.fromJson(Map<String, dynamic> json) => _$MatchFromJson(json);

@override@JsonKey() final  String id;
/// The two uids, sorted.
 final  List<String> _users;
/// The two uids, sorted.
@override@JsonKey() List<String> get users {
  if (_users is EqualUnmodifiableListView) return _users;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_users);
}

@override@TimestampConverter() final  DateTime? createdAt;
/// Null until the first message is sent.
@override final  String? lastMessage;
/// Time of the last message; the match Function sets it to [createdAt] at
/// first so new matches sort correctly in the list.
@override@TimestampConverter() final  DateTime? lastMessageAt;
/// Unread message count per uid.
 final  Map<String, int> _unread;
/// Unread message count per uid.
@override@JsonKey() Map<String, int> get unread {
  if (_unread is EqualUnmodifiableMapView) return _unread;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_unread);
}

/// False after an unmatch; the chat is hidden for both users.
@override@JsonKey() final  bool isActive;
/// When each uid last typed.
 final  Map<String, DateTime> _typing;
/// When each uid last typed.
@override@JsonKey()@TimestampConverter() Map<String, DateTime> get typing {
  if (_typing is EqualUnmodifiableMapView) return _typing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_typing);
}

/// When each uid deleted the chat for themselves. Messages up to then are
/// hidden for that uid only; a newer message brings the chat back.
 final  Map<String, DateTime> _clearedAt;
/// When each uid deleted the chat for themselves. Messages up to then are
/// hidden for that uid only; a newer message brings the chat back.
@override@JsonKey()@TimestampConverter() Map<String, DateTime> get clearedAt {
  if (_clearedAt is EqualUnmodifiableMapView) return _clearedAt;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_clearedAt);
}


/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchCopyWith<_Match> get copyWith => __$MatchCopyWithImpl<_Match>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Match&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.users, _users)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.lastMessageAt, lastMessageAt) || other.lastMessageAt == lastMessageAt)&&const DeepCollectionEquality().equals(other.unread, _unread)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&const DeepCollectionEquality().equals(other.typing, _typing)&&const DeepCollectionEquality().equals(other.clearedAt, _clearedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_users),createdAt,lastMessage,lastMessageAt,const DeepCollectionEquality().hash(_unread),isActive,const DeepCollectionEquality().hash(_typing),const DeepCollectionEquality().hash(_clearedAt));
}

@override
String toString() {
    return 'Match(id: $id, users: $users, createdAt: $createdAt, lastMessage: $lastMessage, lastMessageAt: $lastMessageAt, unread: $unread, isActive: $isActive, typing: $typing, clearedAt: $clearedAt)';
}


}

/// @nodoc
abstract mixin class _$MatchCopyWith<$Res> implements $MatchCopyWith<$Res> {
  factory _$MatchCopyWith(_Match value, $Res Function(_Match) _then) = __$MatchCopyWithImpl;
@override @useResult
$Res call({
 String id, List<String> users,@TimestampConverter() DateTime? createdAt, String? lastMessage,@TimestampConverter() DateTime? lastMessageAt, Map<String, int> unread, bool isActive,@TimestampConverter() Map<String, DateTime> typing,@TimestampConverter() Map<String, DateTime> clearedAt
});




}
/// @nodoc
class __$MatchCopyWithImpl<$Res>
    implements _$MatchCopyWith<$Res> {
  __$MatchCopyWithImpl(this._self, this._then);

  final _Match _self;
  final $Res Function(_Match) _then;

/// Create a copy of Match
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? users = null,Object? createdAt = freezed,Object? lastMessage = freezed,Object? lastMessageAt = freezed,Object? unread = null,Object? isActive = null,Object? typing = null,Object? clearedAt = null,}) {
  return _then(_Match(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,users: null == users ? _self._users : users // ignore: cast_nullable_to_non_nullable
as List<String>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as String?,lastMessageAt: freezed == lastMessageAt ? _self.lastMessageAt : lastMessageAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unread: null == unread ? _self._unread : unread // ignore: cast_nullable_to_non_nullable
as Map<String, int>,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,typing: null == typing ? _self._typing : typing // ignore: cast_nullable_to_non_nullable
as Map<String, DateTime>,clearedAt: null == clearedAt ? _self._clearedAt : clearedAt // ignore: cast_nullable_to_non_nullable
as Map<String, DateTime>,
  ));
}


}

// dart format on
