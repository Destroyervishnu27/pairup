import 'package:flutter/material.dart';

import '../theme/pairup_colors.dart';
import '../theme/pairup_theme.dart';

/// Secondary action: a white pill button with a thin border.
///
/// Pass [foregroundColor] and [borderColor] for use on dark backgrounds
/// (for example "Keep swiping" on the match screen).
class PairUpOutlineButton extends StatelessWidget {
  const PairUpOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.foregroundColor,
    this.backgroundColor,
    this.borderColor,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool isLoading;
  final bool expand;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final foreground = foregroundColor ?? PairUpColors.ink;

    final button = OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: foreground,
        disabledForegroundColor: foreground.withValues(alpha: 0.5),
        backgroundColor: backgroundColor,
        side: borderColor == null ? null : BorderSide(color: borderColor!),
      ),
      child: isLoading
          ? SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: foreground),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[icon!, const SizedBox(width: 8)],
                Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
    );

    return expand
        ? SizedBox(width: double.infinity, height: PairUpTheme.buttonHeight, child: button)
        : button;
  }
}
