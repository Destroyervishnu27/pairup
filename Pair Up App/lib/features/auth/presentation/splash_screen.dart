import 'package:flutter/material.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';

/// Shown while the auth state and profile load; the router redirects away
/// as soon as the session is known.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const PairUpLogo(size: 96, onGradient: true),
              const SizedBox(height: 20),
              Text(
                Strings.appName,
                style: PairUpTextStyles.wordmark.copyWith(color: PairUpColors.onBrand),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
