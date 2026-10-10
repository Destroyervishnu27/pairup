import 'package:flutter/material.dart';

import '../models/report.dart';
import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';
import 'admin_strings.dart';

/// Small rounded label: error red = open, gold = in review, green = closed.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.label, required this.color});

  factory StatusPill.report(Report report) {
    final action = report.action;
    return switch (report.status) {
      ReportStatus.open => StatusPill(
        label: AdminStrings.reportStatus(ReportStatus.open),
        color: PairUpColors.error,
      ),
      ReportStatus.inReview => StatusPill(
        label: AdminStrings.reportStatus(ReportStatus.inReview),
        color: PairUpColors.superLike,
      ),
      ReportStatus.closed => StatusPill(
        label: action == null
            ? AdminStrings.reportStatus(ReportStatus.closed)
            : AdminStrings.reportAction(action),
        color: PairUpColors.success,
      ),
    };
  }

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: PairUpTextStyles.caption.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// White rounded panel used for every admin card.
class AdminCard extends StatelessWidget {
  const AdminCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    // A Material, not a decorated box, so list tiles and buttons inside it
    // can paint their ink.
    return Material(
      color: PairUpColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: PairUpColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Screen title with an optional subtitle and trailing action.
class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({super.key, required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: PairUpTextStyles.heading),
              if (subtitle != null) Text(subtitle!, style: PairUpTextStyles.bodyMuted),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Compact action button for moderation cards, tinted with [color].
class AdminActionButton extends StatelessWidget {
  const AdminActionButton({
    super.key,
    required this.label,
    required this.color,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final Color color;
  final VoidCallback? onPressed;

  /// Solid [color] with white text; otherwise a soft tint with coloured text.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: filled ? color : color.withValues(alpha: 0.14),
        foregroundColor: filled ? PairUpColors.onBrand : color,
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: PairUpTextStyles.caption.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
      ),
      child: Text(label),
    );
  }
}

/// Asks the moderator to confirm a destructive action.
Future<bool> confirmAdminAction(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text(AdminStrings.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: PairUpColors.error),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Runs a moderation action and reports the outcome in a snackbar.
Future<void> runAdminAction(BuildContext context, Future<void> Function() action) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(AdminStrings.done)));
  } on Exception {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(AdminStrings.genericError)));
  }
}
