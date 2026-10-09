import 'package:flutter/material.dart';

import '../theme/pairup_colors.dart';

/// Fills its area with the brand gradient (splash, login header, onboarding).
class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, this.child, this.borderRadius});

  final Widget? child;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(gradient: PairUpColors.brandGradient, borderRadius: borderRadius),
      child: child ?? const SizedBox.expand(),
    );
  }
}
