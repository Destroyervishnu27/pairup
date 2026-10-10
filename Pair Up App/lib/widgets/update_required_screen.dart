import 'package:flutter/material.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../app/strings.dart';

/// Shown instead of the app when this build is older than the minimum version
/// set by an admin. The user has to update from the store to continue.
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PairUpLogo(size: 88, onGradient: true),
                const SizedBox(height: 28),
                Text(
                  Strings.updateRequiredTitle,
                  textAlign: TextAlign.center,
                  style: PairUpTextStyles.heading.copyWith(color: PairUpColors.onBrand),
                ),
                const SizedBox(height: 12),
                Text(
                  Strings.updateRequiredMessage,
                  textAlign: TextAlign.center,
                  style: PairUpTextStyles.body.copyWith(color: PairUpColors.onBrand),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
