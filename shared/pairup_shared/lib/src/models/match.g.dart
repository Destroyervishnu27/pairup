// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'match.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Match _$MatchFromJson(Map<String, dynamic> json) => _Match(
  id: json['id'] as String? ?? '',
  users:
      (json['users'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  createdAt: _$JsonConverterFromJson<Object, DateTime>(
    json['createdAt'],
    const TimestampConverter().fromJson,
  ),
  lastMessage: json['lastMessage'] as String?,
  lastMessageAt: _$JsonConverterFromJson<Object, DateTime>(
    json['lastMessageAt'],
    const TimestampConverter().fromJson,
  ),
  unread:
      (json['unread'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const <String, int>{},
  isActive: json['isActive'] as bool? ?? true,
  typing:
      (json['typing'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, const TimestampConverter().fromJson(e as Object)),
      ) ??
      const <String, DateTime>{},
  clearedAt:
      (json['clearedAt'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, const TimestampConverter().fromJson(e as Object)),
      ) ??
      const <String, DateTime>{},
);

Map<String, dynamic> _$MatchToJson(_Match instance) => <String, dynamic>{
  'id': instance.id,
  'users': instance.users,
  'createdAt': _$JsonConverterToJson<Object, DateTime>(
    instance.createdAt,
    const TimestampConverter().toJson,
  ),
  'lastMessage': instance.lastMessage,
  'lastMessageAt': _$JsonConverterToJson<Object, DateTime>(
    instance.lastMessageAt,
    const TimestampConverter().toJson,
  ),
  'unread': instance.unread,
  'isActive': instance.isActive,
  'typing': instance.typing.map(
    (k, e) => MapEntry(k, const TimestampConverter().toJson(e)),
  ),
  'clearedAt': instance.clearedAt.map(
    (k, e) => MapEntry(k, const TimestampConverter().toJson(e)),
  ),
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
