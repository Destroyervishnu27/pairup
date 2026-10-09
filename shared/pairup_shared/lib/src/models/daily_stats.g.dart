// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DailyStats _$DailyStatsFromJson(Map<String, dynamic> json) => _DailyStats(
  date: json['date'] as String? ?? '',
  signups: (json['signups'] as num?)?.toInt() ?? 0,
  activeUsers: (json['activeUsers'] as num?)?.toInt() ?? 0,
  matches: (json['matches'] as num?)?.toInt() ?? 0,
  reports: (json['reports'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$DailyStatsToJson(_DailyStats instance) =>
    <String, dynamic>{
      'date': instance.date,
      'signups': instance.signups,
      'activeUsers': instance.activeUsers,
      'matches': instance.matches,
      'reports': instance.reports,
    };
