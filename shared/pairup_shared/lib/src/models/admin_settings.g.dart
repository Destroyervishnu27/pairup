// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminSettings _$AdminSettingsFromJson(Map<String, dynamic> json) =>
    _AdminSettings(
      dailyLikeLimit: (json['dailyLikeLimit'] as num?)?.toInt() ?? 50,
      minAge: (json['minAge'] as num?)?.toInt() ?? 18,
      bannedWords:
          (json['bannedWords'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      minAppVersion: json['minAppVersion'] as String? ?? '',
    );

Map<String, dynamic> _$AdminSettingsToJson(_AdminSettings instance) =>
    <String, dynamic>{
      'dailyLikeLimit': instance.dailyLikeLimit,
      'minAge': instance.minAge,
      'bannedWords': instance.bannedWords,
      'minAppVersion': instance.minAppVersion,
    };
