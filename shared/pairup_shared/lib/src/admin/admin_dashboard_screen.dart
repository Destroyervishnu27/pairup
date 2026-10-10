import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/daily_stats.dart';
import '../models/report.dart';
import '../providers/admin_providers.dart';
import '../providers/session_providers.dart';
import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';
import '../widgets/pairup_avatar.dart';
import '../widgets/state_views.dart';
import 'admin_strings.dart';
import 'admin_widgets.dart';

/// KPI cards, the latest reports and the sign-ups chart.
///
/// The same screen serves web (wide: cards in a row, table beside the chart)
/// and mobile (narrow: everything stacked).
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key, this.onOpenReports});

  /// Opens the Reports screen; called from the "Review" buttons.
  final VoidCallback? onOpenReports;

  /// Widths from which the layout uses four KPI columns and two panels.
  static const _wide = 900.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);

    return summary.when(
      loading: () => const LoadingView(),
      error: (_, _) => ErrorView(
        message: AdminStrings.dashboardError,
        retryLabel: AdminStrings.tryAgain,
        onRetry: () => ref.invalidate(dashboardSummaryProvider),
      ),
      data: (data) => LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _wide;
          final cards = [
            _KpiCard(label: AdminStrings.totalUsers, value: data.totalUsers),
            _KpiCard(label: AdminStrings.dailyActive, value: data.dailyActive),
            _KpiCard(label: AdminStrings.newMatches, value: data.newMatches),
            _KpiCard(
              label: AdminStrings.openReports,
              value: data.openReports,
              valueColor: data.openReports > 0 ? PairUpColors.error : null,
            ),
          ];
          final reports = _RecentReports(onOpenReports: onOpenReports);
          final chart = _SignupsChart(days: data.days);

          return ListView(
            padding: EdgeInsets.all(isWide ? 32 : 16),
            children: [
              const AdminPageHeader(
                title: AdminStrings.dashboard,
                subtitle: AdminStrings.last7Days,
              ),
              const SizedBox(height: 20),
              if (isWide)
                Row(
                  children: [
                    for (var i = 0; i < cards.length; i++) ...[
                      if (i > 0) const SizedBox(width: 16),
                      Expanded(child: cards[i]),
                    ],
                  ],
                )
              else
                GridView(
                  // A fixed height keeps the label and number from overflowing
                  // on narrow phones, whatever the card's width.
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 108,
                  ),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: cards,
                ),
              const SizedBox(height: 20),
              if (isWide)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 5, child: reports),
                      const SizedBox(width: 16),
                      Expanded(flex: 4, child: chart),
                    ],
                  ),
                )
              else ...[
                chart,
                const SizedBox(height: 16),
                reports,
              ],
            ],
          );
        },
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.label, required this.value, this.valueColor});

  final String label;
  final int value;
  final Color? valueColor;

  /// 12480 -> "12,480".
  static String _grouped(int number) => number.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PairUpTextStyles.bodyMuted,
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _grouped(value),
              style: PairUpTextStyles.heading.copyWith(fontSize: 30, color: valueColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentReports extends ConsumerWidget {
  const _RecentReports({required this.onOpenReports});

  final VoidCallback? onOpenReports;

  /// Rows shown on the dashboard; the full queue is on the Reports screen.
  static const _rows = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = ref.watch(recentReportsProvider);

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AdminStrings.recentReports, style: PairUpTextStyles.title),
          const SizedBox(height: 12),
          reports.when(
            loading: () => const Padding(padding: EdgeInsets.all(24), child: LoadingView()),
            error: (_, _) => Text(AdminStrings.reportsError, style: PairUpTextStyles.bodyMuted),
            data: (list) => list.isEmpty
                ? Text(AdminStrings.noReports, style: PairUpTextStyles.bodyMuted)
                : Column(
                    children: [
                      for (final report in list.take(_rows))
                        _ReportRow(report: report, onOpenReports: onOpenReports),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _ReportRow extends ConsumerWidget {
  const _ReportRow({required this.report, required this.onOpenReports});

  final Report report;
  final VoidCallback? onOpenReports;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reported = ref.watch(userProfileProvider(report.reportedId)).value;
    final isClosed = report.status == ReportStatus.closed;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: PairUpColors.line))),
      child: Row(
        children: [
          PairUpAvatar(imageUrl: reported?.primaryPhoto, name: reported?.name, size: 34),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Text(
              reported?.name ?? report.reportedId,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PairUpTextStyles.body,
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              AdminStrings.reportReason(report.reason),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PairUpTextStyles.body,
            ),
          ),
          StatusPill.report(report),
          const SizedBox(width: 10),
          AdminActionButton(
            label: isClosed ? AdminStrings.view : AdminStrings.review,
            color: isClosed ? PairUpColors.muted : PairUpColors.primary,
            onPressed: onOpenReports,
          ),
        ],
      ),
    );
  }
}

class _SignupsChart extends StatelessWidget {
  const _SignupsChart({required this.days});

  final List<DailyStats> days;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final highest = days.fold(0, (max, day) => day.signups > max ? day.signups : max);

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AdminStrings.signupsPerDay, style: PairUpTextStyles.title),
          const SizedBox(height: 20),
          SizedBox(
            height: 240,
            child: days.isEmpty
                ? Center(child: Text(AdminStrings.noStats, style: PairUpTextStyles.bodyMuted))
                : BarChart(
                    BarChartData(
                      maxY: highest == 0 ? 1 : highest * 1.15,
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        leftTitles: const AxisTitles(),
                        rightTitles: const AxisTitles(),
                        topTitles: const AxisTitles(),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              final day = index >= 0 && index < days.length
                                  ? days[index].day
                                  : null;
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  day == null ? '' : _weekdays[day.weekday - 1],
                                  style: PairUpTextStyles.caption,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < days.length; i++)
                          BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: days[i].signups.toDouble(),
                                width: 22,
                                borderRadius: BorderRadius.circular(6),
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [PairUpColors.primary, PairUpColors.secondary],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
