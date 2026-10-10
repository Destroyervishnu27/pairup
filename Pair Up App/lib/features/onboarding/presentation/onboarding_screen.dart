import 'package:flutter/material.dart';

import '../../../app/strings.dart';
import '../../../widgets/coming_soon_view.dart';

/// Profile setup steps 1-4 (task 3.5). Placeholder until that task is built.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.onboardingTitle)),
      body: const ComingSoonView(title: Strings.onboardingTitle),
    );
  }
}
