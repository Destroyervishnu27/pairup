import 'package:flutter/material.dart';

import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';
import '../theme/pairup_theme.dart';

/// Small rounded label for interests and soft badges.
///
/// Tint background with pink text by default; filled pink with white text when
/// [selected]. Give it [onTap] to make it a toggle.
class PairUpChip extends StatelessWidget {
  const PairUpChip({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;

  /// Overrides for special cases, e.g. translucent chips on a photo card.
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final background = backgroundColor ?? (selected ? PairUpColors.primary : PairUpColors.tint);
    final foreground = foregroundColor ?? (selected ? PairUpColors.onBrand : PairUpColors.primary);
    final radius = BorderRadius.circular(PairUpTheme.chipRadius);

    return Material(
      color: background,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: foreground),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: PairUpTextStyles.caption.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
