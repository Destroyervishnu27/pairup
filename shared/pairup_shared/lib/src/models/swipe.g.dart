// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'swipe.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Swipe _$SwipeFromJson(Map<String, dynamic> json) => _Swipe(
  targetUid: json['targetUid'] as String? ?? '',
  direction: $enumDecode(_$SwipeDirectionEnumMap, json['direction']),
  createdAt: _$JsonConverterFromJson<Object, DateTime>(
    json['createdAt'],
    const TimestampConverter().fromJson,
  ),
);

Map<String, dynamic> _$SwipeToJson(_Swipe instance) => <String, dynamic>{
  'targetUid': instance.targetUid,
  'direction': _$SwipeDirectionEnumMap[instance.direction]!,
  'createdAt': _$JsonConverterToJson<Object, DateTime>(
    instance.createdAt,
    const TimestampConverter().toJson,
  ),
};

const _$SwipeDirectionEnumMap = {
  SwipeDirection.like: 'like',
  SwipeDirection.pass: 'pass',
  SwipeDirection.superlike: 'superlike',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
