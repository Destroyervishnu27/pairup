import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../utils/converters.dart';

part 'report.freezed.dart';
part 'report.g.dart';

/// Where a report is in the moderation queue.
enum ReportStatus { open, inReview, closed }

/// Why a user was reported.
enum ReportReason { fakeProfile, harassment, spam, explicitPhoto, underage, other }

/// What a moderator did with a report.
enum ReportAction { ban, warn, dismiss }

/// A report stored at `reports/{auto id}`. Users can only create reports;
/// moderators read and update them.
@freezed
abstract class Report with _$Report {
  const Report._();

  const factory Report({
    @Default('') String id,
    required String reporterId,
    required String reportedId,
    required ReportReason reason,
    @Default('') String details,

    /// Set when the report was filed from a chat, so moderators can see context.
    String? matchId,
    @Default(ReportStatus.open) ReportStatus status,
    ReportAction? action,

    /// Uid of the moderator who handled it.
    String? handledBy,
    @TimestampConverter() DateTime? createdAt,
  }) = _Report;

  factory Report.fromJson(Map<String, dynamic> json) => _$ReportFromJson(json);

  factory Report.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      Report.fromJson({...?doc.data(), 'id': doc.id});

  Map<String, dynamic> toFirestore() => toJson()..remove('id');

  /// Longest free-text detail a reporter may add.
  static const maxDetailsLength = 500;
}
