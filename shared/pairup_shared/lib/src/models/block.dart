import 'package:freezed_annotation/freezed_annotation.dart';

import '../utils/converters.dart';

part 'block.freezed.dart';
part 'block.g.dart';

/// A block stored at `blocks/{blockerUid_blockedUid}`. A blocked user
/// disappears on both sides.
@freezed
abstract class Block with _$Block {
  const factory Block({
    required String blockerId,
    required String blockedId,
    @TimestampConverter() DateTime? createdAt,
  }) = _Block;

  factory Block.fromJson(Map<String, dynamic> json) => _$BlockFromJson(json);
}
