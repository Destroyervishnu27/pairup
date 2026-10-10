// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moderation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PhotoReview _$PhotoReviewFromJson(Map<String, dynamic> json) => _PhotoReview(
  id: json['id'] as String? ?? '',
  uid: json['uid'] as String,
  storagePath: json['storagePath'] as String,
  photoUrl: json['photoUrl'] as String?,
  adult: json['adult'] as String? ?? 'UNKNOWN',
  violence: json['violence'] as String? ?? 'UNKNOWN',
  racy: json['racy'] as String? ?? 'UNKNOWN',
  status:
      $enumDecodeNullable(_$PhotoReviewStatusEnumMap, json['status']) ??
      PhotoReviewStatus.pending,
  handledBy: json['handledBy'] as String?,
  createdAt: _$JsonConverterFromJson<Object, DateTime>(
    json['createdAt'],
    const TimestampConverter().fromJson,
  ),
);

Map<String, dynamic> _$PhotoReviewToJson(_PhotoReview instance) =>
    <String, dynamic>{
      'id': instance.id,
      'uid': instance.uid,
      'storagePath': instance.storagePath,
      'photoUrl': instance.photoUrl,
      'adult': instance.adult,
      'violence': instance.violence,
      'racy': instance.racy,
      'status': _$PhotoReviewStatusEnumMap[instance.status]!,
      'handledBy': instance.handledBy,
      'createdAt': _$JsonConverterToJson<Object, DateTime>(
        instance.createdAt,
        const TimestampConverter().toJson,
      ),
    };

const _$PhotoReviewStatusEnumMap = {
  PhotoReviewStatus.pending: 'pending',
  PhotoReviewStatus.approved: 'approved',
  PhotoReviewStatus.removed: 'removed',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

_Verification _$VerificationFromJson(Map<String, dynamic> json) =>
    _Verification(
      uid: json['uid'] as String? ?? '',
      selfieUrl: json['selfieUrl'] as String,
      status:
          $enumDecodeNullable(_$VerificationStatusEnumMap, json['status']) ??
          VerificationStatus.pending,
      handledBy: json['handledBy'] as String?,
      createdAt: _$JsonConverterFromJson<Object, DateTime>(
        json['createdAt'],
        const TimestampConverter().fromJson,
      ),
    );

Map<String, dynamic> _$VerificationToJson(_Verification instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'selfieUrl': instance.selfieUrl,
      'status': _$VerificationStatusEnumMap[instance.status]!,
      'handledBy': instance.handledBy,
      'createdAt': _$JsonConverterToJson<Object, DateTime>(
        instance.createdAt,
        const TimestampConverter().toJson,
      ),
    };

const _$VerificationStatusEnumMap = {
  VerificationStatus.pending: 'pending',
  VerificationStatus.approved: 'approved',
  VerificationStatus.rejected: 'rejected',
};

_AdminAccount _$AdminAccountFromJson(Map<String, dynamic> json) =>
    _AdminAccount(
      uid: json['uid'] as String,
      email: json['email'] as String?,
      role: json['role'] as String,
      disabled: json['disabled'] as bool? ?? false,
    );

Map<String, dynamic> _$AdminAccountToJson(_AdminAccount instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'email': instance.email,
      'role': instance.role,
      'disabled': instance.disabled,
    };

_BroadcastResult _$BroadcastResultFromJson(Map<String, dynamic> json) =>
    _BroadcastResult(
      users: (json['users'] as num?)?.toInt() ?? 0,
      delivered: (json['delivered'] as num?)?.toInt() ?? 0,
      failed: (json['failed'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$BroadcastResultToJson(_BroadcastResult instance) =>
    <String, dynamic>{
      'users': instance.users,
      'delivered': instance.delivered,
      'failed': instance.failed,
    };
