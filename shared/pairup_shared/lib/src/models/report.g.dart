// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Report _$ReportFromJson(Map<String, dynamic> json) => _Report(
  id: json['id'] as String? ?? '',
  reporterId: json['reporterId'] as String,
  reportedId: json['reportedId'] as String,
  reason: $enumDecode(_$ReportReasonEnumMap, json['reason']),
  details: json['details'] as String? ?? '',
  matchId: json['matchId'] as String?,
  status:
      $enumDecodeNullable(_$ReportStatusEnumMap, json['status']) ??
      ReportStatus.open,
  action: $enumDecodeNullable(_$ReportActionEnumMap, json['action']),
  handledBy: json['handledBy'] as String?,
  createdAt: _$JsonConverterFromJson<Object, DateTime>(
    json['createdAt'],
    const TimestampConverter().fromJson,
  ),
);

Map<String, dynamic> _$ReportToJson(_Report instance) => <String, dynamic>{
  'id': instance.id,
  'reporterId': instance.reporterId,
  'reportedId': instance.reportedId,
  'reason': _$ReportReasonEnumMap[instance.reason]!,
  'details': instance.details,
  'matchId': instance.matchId,
  'status': _$ReportStatusEnumMap[instance.status]!,
  'action': _$ReportActionEnumMap[instance.action],
  'handledBy': instance.handledBy,
  'createdAt': _$JsonConverterToJson<Object, DateTime>(
    instance.createdAt,
    const TimestampConverter().toJson,
  ),
};

const _$ReportReasonEnumMap = {
  ReportReason.fakeProfile: 'fakeProfile',
  ReportReason.harassment: 'harassment',
  ReportReason.spam: 'spam',
  ReportReason.explicitPhoto: 'explicitPhoto',
  ReportReason.underage: 'underage',
  ReportReason.other: 'other',
};

const _$ReportStatusEnumMap = {
  ReportStatus.open: 'open',
  ReportStatus.inReview: 'inReview',
  ReportStatus.closed: 'closed',
};

const _$ReportActionEnumMap = {
  ReportAction.ban: 'ban',
  ReportAction.warn: 'warn',
  ReportAction.dismiss: 'dismiss',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
