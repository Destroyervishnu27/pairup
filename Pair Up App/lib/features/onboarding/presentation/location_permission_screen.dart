import 'package:flutter/material.dart';

import '../../../app/strings.dart';
import '../../../widgets/coming_soon_view.dart';

/// Location permission, onboarding step 5 (task 3.5). Placeholder until that task is built.
class LocationPermissionScreen extends StatelessWidget {
  const LocationPermissionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.locationTitle)),
      body: const ComingSoonView(title: Strings.locationTitle),
    );
  }
}
