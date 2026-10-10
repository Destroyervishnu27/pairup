// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'private_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PrivateProfile _$PrivateProfileFromJson(Map<String, dynamic> json) =>
    _PrivateProfile(
      phone: json['phone'] as String?,
      dob: _$JsonConverterFromJson<Object, DateTime>(
        json['dob'],
        const TimestampConverter().fromJson,
      ),
      exactLocation: _$JsonConverterFromJson<Object, GeoPoint>(
        json['exactLocation'],
        const GeoPointConverter().fromJson,
      ),
      fcmTokens:
          (json['fcmTokens'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      notificationsMuted: json['notificationsMuted'] as bool? ?? false,
      likesToday: (json['likesToday'] as num?)?.toInt() ?? 0,
      likesResetAt: _$JsonConverterFromJson<Object, DateTime>(
        json['likesResetAt'],
        const TimestampConverter().fromJson,
      ),
    );

Map<String, dynamic> _$PrivateProfileToJson(_PrivateProfile instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'dob': _$JsonConverterToJson<Object, DateTime>(
        instance.dob,
        const TimestampConverter().toJson,
      ),
      'exactLocation': _$JsonConverterToJson<Object, GeoPoint>(
        instance.exactLocation,
        const GeoPointConverter().toJson,
      ),
      'fcmTokens': instance.fcmTokens,
      'notificationsMuted': instance.notificationsMuted,
      'likesToday': instance.likesToday,
      'likesResetAt': _$JsonConverterToJson<Object, DateTime>(
        instance.likesResetAt,
        const TimestampConverter().toJson,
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
