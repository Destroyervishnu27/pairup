import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';
import '../application/safety_controller.dart';

/// User-facing label of a report reason.
String reportReasonLabel(ReportReason reason) => switch (reason) {
  ReportReason.fakeProfile => Strings.reasonFakeProfile,
  ReportReason.harassment => Strings.reasonHarassment,
  ReportReason.spam => Strings.reasonSpam,
  ReportReason.explicitPhoto => Strings.reasonExplicitPhoto,
  ReportReason.underage => Strings.reasonUnderage,
  ReportReason.other => Strings.reasonOther,
};

/// Opens the report sheet for [reportedId]. Pass [matchId] when reporting from
/// a chat so moderators can see the conversation.
Future<void> showReportSheet(
  BuildContext context, {
  required String reportedId,
  String? matchId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReportSheet(reportedId: reportedId, matchId: matchId),
  );
}

/// Asks for confirmation, then blocks [blockedId]. Returns true when blocked,
/// so the caller can leave the profile or chat.
Future<bool> confirmAndBlock(
  BuildContext context,
  WidgetRef ref, {
  required String blockedId,
  required String name,
}) async {
  final confirmed = await _confirm(
    context,
    title: Strings.blockTitle(name),
    message: Strings.blockMessage,
    action: Strings.block,
  );
  if (!confirmed || !context.mounted) return false;

  final messenger = ScaffoldMessenger.of(context);
  final blocked = await ref.read(safetyControllerProvider).block(blockedId);
  messenger.showSnackBar(
    SnackBar(content: Text(blocked ? Strings.blockedDone(name) : Strings.genericError)),
  );
  return blocked;
}

/// Asks for confirmation, then ends the match. Returns true when unmatched.
Future<bool> confirmAndUnmatch(
  BuildContext context,
  WidgetRef ref, {
  required String matchId,
  required String name,
}) async {
  final confirmed = await _confirm(
    context,
    title: Strings.unmatchTitle(name),
    message: Strings.unmatchMessage,
    action: Strings.unmatch,
  );
  if (!confirmed || !context.mounted) return false;

  final messenger = ScaffoldMessenger.of(context);
  final done = await ref.read(safetyControllerProvider).unmatch(matchId);
  if (!done) messenger.showSnackBar(const SnackBar(content: Text(Strings.genericError)));
  return done;
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(Strings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: PairUpColors.error),
          child: Text(action),
        ),
      ],
    ),
  );
  return result ?? false;
}

class _ReportSheet extends ConsumerStatefulWidget {
  const _ReportSheet({required this.reportedId, this.matchId});

  final String reportedId;
  final String? matchId;

  @override
  ConsumerState<_ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends ConsumerState<_ReportSheet> {
  final _details = TextEditingController();
  ReportReason? _reason;
  bool _sending = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final reason = _reason;
    if (reason == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _sending = true);
    final sent = await ref
        .read(safetyControllerProvider)
        .report(
          reportedId: widget.reportedId,
          reason: reason,
          details: _details.text,
          matchId: widget.matchId,
        );
    if (!mounted) return;
    setState(() => _sending = false);

    if (sent) navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(sent ? Strings.reportSent : Strings.genericError)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Keeps the sheet above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Strings.reportTitle, style: PairUpTextStyles.title),
              const SizedBox(height: 4),
              Text(Strings.reportSubtitle, style: PairUpTextStyles.bodyMuted),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final reason in ReportReason.values)
                    PairUpChip(
                      label: reportReasonLabel(reason),
                      selected: _reason == reason,
                      onTap: () => setState(() => _reason = reason),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _details,
                minLines: 2,
                maxLines: 4,
                maxLength: Report.maxDetailsLength,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: Strings.reportDetailsHint),
              ),
              const SizedBox(height: 8),
              PairUpGradientButton(
                label: Strings.sendReport,
                isLoading: _sending,
                onPressed: _reason == null ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
