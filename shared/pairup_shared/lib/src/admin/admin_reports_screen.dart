import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/message.dart';
import '../models/report.dart';
import '../providers/admin_providers.dart';
import '../providers/repository_providers.dart';
import '../providers/session_providers.dart';
import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';
import '../widgets/pairup_avatar.dart';
import '../widgets/state_views.dart';
import 'admin_strings.dart';
import 'admin_user_detail_screen.dart';
import 'admin_widgets.dart';

/// The moderation queue: reports filtered by status, each with Ban, Warn and
/// Dismiss. Viewers can read the queue but not act on it.
class AdminReportsScreen extends ConsumerStatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  ConsumerState<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends ConsumerState<AdminReportsScreen> {
  ReportStatus _status = ReportStatus.open;

  @override
  Widget build(BuildContext context) {
    final reports = ref.watch(reportsByStatusProvider(_status));
    final canModerate = ref.watch(adminRoleProvider).value?.canModerate ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AdminPageHeader(title: AdminStrings.reports),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final status in ReportStatus.values)
                    ChoiceChip(
                      label: Text(
                        status == _status && reports.hasValue
                            ? '${AdminStrings.reportStatus(status)} · ${reports.value!.length}'
                            : AdminStrings.reportStatus(status),
                      ),
                      selected: status == _status,
                      showCheckmark: false,
                      labelStyle: PairUpTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: status == _status ? PairUpColors.onBrand : PairUpColors.ink,
                      ),
                      backgroundColor: PairUpColors.surface,
                      side: const BorderSide(color: PairUpColors.line),
                      onSelected: (_) => setState(() => _status = status),
                    ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: reports.when(
            loading: () => const LoadingView(),
            error: (_, _) => ErrorView(
              message: AdminStrings.reportsError,
              retryLabel: AdminStrings.tryAgain,
              onRetry: () => ref.invalidate(reportsByStatusProvider(_status)),
            ),
            data: (list) => list.isEmpty
                ? const EmptyView(title: AdminStrings.reportsEmpty, icon: Icons.inbox_outlined)
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, index) => Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: _ReportCard(report: list[index], canModerate: canModerate),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _ReportCard extends ConsumerWidget {
  const _ReportCard({required this.report, required this.canModerate});

  final Report report;
  final bool canModerate;

  Future<void> _close(BuildContext context, WidgetRef ref, ReportAction action) async {
    final moderatorId = ref.read(currentUidProvider);
    if (moderatorId == null) return;
    final name = ref.read(userProfileProvider(report.reportedId)).value?.name ?? report.reportedId;

    if (action == ReportAction.ban) {
      final confirmed = await confirmAdminAction(
        context,
        title: AdminStrings.banConfirmTitle(name),
        message: AdminStrings.banConfirmMessage,
        action: AdminStrings.ban,
      );
      if (!confirmed || !context.mounted) return;
    }

    await runAdminAction(context, () async {
      if (action == ReportAction.ban) {
        await ref.read(adminRepositoryProvider).banUser(report.reportedId);
      }
      await ref
          .read(reportRepositoryProvider)
          .updateReport(
            report.id,
            status: ReportStatus.closed,
            handledBy: moderatorId,
            action: action,
          );
    });
  }

  Future<void> _startReview(BuildContext context, WidgetRef ref) async {
    final moderatorId = ref.read(currentUidProvider);
    if (moderatorId == null) return;
    await runAdminAction(
      context,
      () => ref
          .read(reportRepositoryProvider)
          .updateReport(report.id, status: ReportStatus.inReview, handledBy: moderatorId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reported = ref.watch(userProfileProvider(report.reportedId)).value;
    final reporter = ref.watch(userProfileProvider(report.reporterId)).value;
    final isClosed = report.status == ReportStatus.closed;
    final matchId = report.matchId;

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AdminUserDetailScreen(uid: report.reportedId),
              ),
            ),
            child: Row(
              children: [
                PairUpAvatar(imageUrl: reported?.primaryPhoto, name: reported?.name, size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reported?.name ?? report.reportedId,
                        style: PairUpTextStyles.title.copyWith(fontSize: 16),
                      ),
                      Text(
                        AdminStrings.reportedBy(
                          reporter?.name ?? report.reporterId,
                          AdminStrings.ago(report.createdAt),
                        ),
                        style: PairUpTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                StatusPill.report(report),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: AdminStrings.reportReason(report.reason),
                  style: PairUpTextStyles.body.copyWith(
                    color: PairUpColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (report.details.isNotEmpty) TextSpan(text: ' — ${report.details}'),
              ],
            ),
            style: PairUpTextStyles.body,
          ),
          if (matchId != null || (canModerate && !isClosed)) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (canModerate && !isClosed) ...[
                  AdminActionButton(
                    label: AdminStrings.ban,
                    color: PairUpColors.error,
                    filled: true,
                    onPressed: () => _close(context, ref, ReportAction.ban),
                  ),
                  AdminActionButton(
                    label: AdminStrings.warn,
                    color: PairUpColors.superLike,
                    onPressed: () => _close(context, ref, ReportAction.warn),
                  ),
                  AdminActionButton(
                    label: AdminStrings.dismiss,
                    color: PairUpColors.muted,
                    onPressed: () => _close(context, ref, ReportAction.dismiss),
                  ),
                  if (report.status == ReportStatus.open)
                    AdminActionButton(
                      label: AdminStrings.startReview,
                      color: PairUpColors.secondary,
                      onPressed: () => _startReview(context, ref),
                    ),
                ],
                if (matchId != null)
                  AdminActionButton(
                    label: AdminStrings.viewChat,
                    color: PairUpColors.secondary,
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => _ChatContextDialog(matchId: matchId, report: report),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Read-only view of the reported conversation.
class _ChatContextDialog extends ConsumerWidget {
  const _ChatContextDialog({required this.matchId, required this.report});

  final String matchId;
  final Report report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AlertDialog(
      title: const Text(AdminStrings.chatContext),
      content: SizedBox(
        width: 420,
        height: 420,
        child: FutureBuilder<List<Message>>(
          future: ref.read(adminRepositoryProvider).recentMessages(matchId),
          builder: (context, snapshot) {
            if (snapshot.hasError) return const ErrorView(message: AdminStrings.genericError);
            final messages = snapshot.data;
            if (messages == null) return const LoadingView();
            if (messages.isEmpty) {
              return Center(
                child: Text(AdminStrings.chatEmpty, style: PairUpTextStyles.bodyMuted),
              );
            }
            return ListView.builder(
              itemCount: messages.length,
              itemBuilder: (_, index) {
                final message = messages[index];
                final fromReported = message.senderId == report.reportedId;
                return Align(
                  alignment: fromReported ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 3),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      // The reported user's messages are tinted so they stand out.
                      color: fromReported ? PairUpColors.tint : PairUpColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: PairUpColors.line),
                    ),
                    child: Text(message.text, style: PairUpTextStyles.body),
                  ),
                );
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AdminStrings.cancel),
        ),
      ],
    );
  }
}
