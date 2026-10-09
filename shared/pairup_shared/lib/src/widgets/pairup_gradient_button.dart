import 'package:flutter/material.dart';

import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';
import '../theme/pairup_theme.dart';

/// Primary call-to-action: a pill button filled with the brand gradient.
///
/// The button is disabled while [onPressed] is null or [isLoading] is true.
class PairUpGradientButton extends StatelessWidget {
  const PairUpGradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  /// Fill the available width (default) or shrink to the label.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    final radius = BorderRadius.circular(PairUpTheme.buttonRadius);

    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(gradient: PairUpColors.brandGradient, borderRadius: radius),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            child: Container(
              height: PairUpTheme.buttonHeight,
              width: expand ? double.infinity : null,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              alignment: expand ? Alignment.center : null,
              child: isLoading
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: PairUpColors.onBrand,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 20, color: PairUpColors.onBrand),
                          const SizedBox(width: 8),
                        ],
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PairUpTextStyles.button.copyWith(color: PairUpColors.onBrand),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
