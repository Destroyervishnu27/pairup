import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/report.dart';
import 'firestore_paths.dart';

/// Creates reports (users) and works the moderation queue (admins).
class ReportRepository {
  ReportRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _reports =>
      _db.collection(FirestorePaths.reports);

  /// Files a report. Users can create reports but never read them back.
  Future<void> createReport({
    required String reporterId,
    required String reportedId,
    required ReportReason reason,
    String details = '',
    String? matchId,
  }) {
    final trimmed = details.trim();
    return _reports.add({
      'reporterId': reporterId,
      'reportedId': reportedId,
      'reason': reason.name,
      'details': trimmed.length > Report.maxDetailsLength
          ? trimmed.substring(0, Report.maxDetailsLength)
          : trimmed,
      'matchId': ?matchId,
      'status': ReportStatus.open.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Admin: reports with [status], newest first.
  Stream<List<Report>> watchReports(ReportStatus status, {int limit = 50}) {
    return _reports
        .where('status', isEqualTo: status.name)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => [for (final doc in snapshot.docs) Report.fromDoc(doc)]);
  }

  /// Admin: the newest reports of any status, for the dashboard.
  Stream<List<Report>> watchRecentReports({int limit = 10}) {
    return _reports
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => [for (final doc in snapshot.docs) Report.fromDoc(doc)]);
  }

  /// Admin: number of reports with [status].
  Future<int> countReports(ReportStatus status) async {
    final result = await _reports.where('status', isEqualTo: status.name).count().get();
    return result.count ?? 0;
  }

  /// Admin: moves a report through the queue and records who handled it.
  Future<void> updateReport(
    String reportId, {
    required ReportStatus status,
    required String handledBy,
    ReportAction? action,
  }) {
    return _reports.doc(reportId).update({
      'status': status.name,
      'handledBy': handledBy,
      'action': ?action?.name,
    });
  }
}
