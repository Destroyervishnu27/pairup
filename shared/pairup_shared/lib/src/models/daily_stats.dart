import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'daily_stats.freezed.dart';
part 'daily_stats.g.dart';

/// One day of totals stored at `stats/daily_YYYY-MM-DD`, written by the
/// `aggregateDailyStats` scheduled Function.
@freezed
abstract class DailyStats with _$DailyStats {
  const DailyStats._();

  const factory DailyStats({
    /// The day as `YYYY-MM-DD`, taken from the document id.
    @Default('') String date,
    @Default(0) int signups,
    @Default(0) int activeUsers,
    @Default(0) int matches,
    @Default(0) int reports,
  }) = _DailyStats;

  factory DailyStats.fromJson(Map<String, dynamic> json) => _$DailyStatsFromJson(json);

  factory DailyStats.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) =>
      DailyStats.fromJson({...?doc.data(), 'date': doc.id.replaceFirst(_idPrefix, '')});

  static const _idPrefix = 'daily_';

  /// Document id for [day], e.g. `daily_2026-10-09`.
  static String docIdFor(DateTime day) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '$_idPrefix${day.year}-${two(day.month)}-${two(day.day)}';
  }

  /// [date] parsed to a [DateTime], or null when the id is malformed.
  DateTime? get day => DateTime.tryParse(date);
}
