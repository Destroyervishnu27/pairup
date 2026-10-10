import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/app_user.dart';
import '../models/daily_stats.dart';
import '../models/moderation.dart';
import '../models/report.dart';
import 'repository_providers.dart';

part 'admin_providers.g.dart';

/// Numbers on the dashboard's four KPI cards.
class DashboardSummary {
  const DashboardSummary({
    required this.totalUsers,
    required this.dailyActive,
    required this.newMatches,
    required this.openReports,
    required this.days,
  });

  final int totalUsers;

  /// Active users on the latest day with stats.
  final int dailyActive;

  /// Matches created over [days].
  final int newMatches;
  final int openReports;

  /// Daily totals, oldest first, for the sign-ups chart.
  final List<DailyStats> days;
}

/// The last seven days of totals, oldest first.
@riverpod
Stream<List<DailyStats>> dailyStats(Ref ref) =>
    ref.watch(adminRepositoryProvider).watchDailyStats();

@riverpod
Future<DashboardSummary> dashboardSummary(Ref ref) async {
  final days = await ref.watch(dailyStatsProvider.future);
  final results = await Future.wait([
    ref.watch(adminRepositoryProvider).countUsers(),
    ref.watch(reportRepositoryProvider).countReports(ReportStatus.open),
  ]);
  return DashboardSummary(
    totalUsers: results[0],
    dailyActive: days.isEmpty ? 0 : days.last.activeUsers,
    newMatches: days.fold(0, (total, day) => total + day.matches),
    openReports: results[1],
    days: days,
  );
}

@riverpod
Stream<List<Report>> recentReports(Ref ref) =>
    ref.watch(reportRepositoryProvider).watchRecentReports();

@riverpod
Stream<List<Report>> reportsByStatus(Ref ref, ReportStatus status) =>
    ref.watch(reportRepositoryProvider).watchReports(status);

/// Newest users, for the admin Users list.
@riverpod
Stream<List<AppUser>> adminUsers(Ref ref) => ref.watch(adminRepositoryProvider).watchUsers();

@riverpod
Future<List<AppUser>> adminUserSearch(Ref ref, String query) =>
    ref.watch(adminRepositoryProvider).searchUsers(query);

@riverpod
Stream<List<PhotoReview>> pendingPhotoReviews(Ref ref) =>
    ref.watch(adminRepositoryProvider).watchPhotoReviews();

@riverpod
Stream<List<Verification>> pendingVerifications(Ref ref) =>
    ref.watch(adminRepositoryProvider).watchVerifications();

@riverpod
Future<List<AdminAccount>> adminAccounts(Ref ref) =>
    ref.watch(adminRepositoryProvider).listAdmins();
