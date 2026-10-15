// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Message _$MessageFromJson(Map<String, dynamic> json) => _Message(
  id: json['id'] as String? ?? '',
  senderId: json['senderId'] as String,
  text: json['text'] as String? ?? '',
  imageUrl: json['imageUrl'] as String?,
  createdAt: _$JsonConverterFromJson<Object, DateTime>(
    json['createdAt'],
    const TimestampConverter().fromJson,
  ),
  readBy:
      (json['readBy'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  deletedFor:
      (json['deletedFor'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  deletedForEveryone: json['deletedForEveryone'] as bool? ?? false,
);

Map<String, dynamic> _$MessageToJson(_Message instance) => <String, dynamic>{
  'id': instance.id,
  'senderId': instance.senderId,
  'text': instance.text,
  'imageUrl': instance.imageUrl,
  'createdAt': _$JsonConverterToJson<Object, DateTime>(
    instance.createdAt,
    const TimestampConverter().toJson,
  ),
  'readBy': instance.readBy,
  'deletedFor': instance.deletedFor,
  'deletedForEveryone': instance.deletedForEveryone,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
