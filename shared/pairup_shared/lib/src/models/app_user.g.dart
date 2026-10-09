// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AgeRange _$AgeRangeFromJson(Map<String, dynamic> json) => _AgeRange(
  min: (json['min'] as num?)?.toInt() ?? 18,
  max: (json['max'] as num?)?.toInt() ?? 35,
);

Map<String, dynamic> _$AgeRangeToJson(_AgeRange instance) => <String, dynamic>{
  'min': instance.min,
  'max': instance.max,
};

_AppUser _$AppUserFromJson(Map<String, dynamic> json) => _AppUser(
  id: json['id'] as String? ?? '',
  name: json['name'] as String? ?? '',
  age: (json['age'] as num?)?.toInt() ?? 0,
  gender: $enumDecodeNullable(_$GenderEnumMap, json['gender']),
  interestedIn:
      (json['interestedIn'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$GenderEnumMap, e))
          .toList() ??
      const <Gender>[],
  bio: json['bio'] as String? ?? '',
  interests:
      (json['interests'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  photos:
      (json['photos'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  job: json['job'] as String?,
  city: json['city'] as String?,
  geohash: json['geohash'] as String?,
  geopoint: _$JsonConverterFromJson<Object, GeoPoint>(
    json['geopoint'],
    const GeoPointConverter().fromJson,
  ),
  ageRange: json['ageRange'] == null
      ? const AgeRange()
      : AgeRange.fromJson(json['ageRange'] as Map<String, dynamic>),
  maxDistanceKm: (json['maxDistanceKm'] as num?)?.toInt() ?? 50,
  profileComplete: json['profileComplete'] as bool? ?? false,
  isActive: json['isActive'] as bool? ?? true,
  isVerified: json['isVerified'] as bool? ?? false,
  isBanned: json['isBanned'] as bool? ?? false,
  lastActive: _$JsonConverterFromJson<Object, DateTime>(
    json['lastActive'],
    const TimestampConverter().fromJson,
  ),
  createdAt: _$JsonConverterFromJson<Object, DateTime>(
    json['createdAt'],
    const TimestampConverter().fromJson,
  ),
);

Map<String, dynamic> _$AppUserToJson(_AppUser instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'age': instance.age,
  'gender': _$GenderEnumMap[instance.gender],
  'interestedIn': instance.interestedIn
      .map((e) => _$GenderEnumMap[e]!)
      .toList(),
  'bio': instance.bio,
  'interests': instance.interests,
  'photos': instance.photos,
  'job': instance.job,
  'city': instance.city,
  'geohash': instance.geohash,
  'geopoint': _$JsonConverterToJson<Object, GeoPoint>(
    instance.geopoint,
    const GeoPointConverter().toJson,
  ),
  'ageRange': instance.ageRange.toJson(),
  'maxDistanceKm': instance.maxDistanceKm,
  'profileComplete': instance.profileComplete,
  'isActive': instance.isActive,
  'isVerified': instance.isVerified,
  'isBanned': instance.isBanned,
  'lastActive': _$JsonConverterToJson<Object, DateTime>(
    instance.lastActive,
    const TimestampConverter().toJson,
  ),
  'createdAt': _$JsonConverterToJson<Object, DateTime>(
    instance.createdAt,
    const TimestampConverter().toJson,
  ),
};

const _$GenderEnumMap = {
  Gender.man: 'man',
  Gender.woman: 'woman',
  Gender.other: 'other',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
