import 'package:flutter/material.dart';

import '../../../app/strings.dart';
import '../../../widgets/coming_soon_view.dart';

/// Distance, age range and show-me filters (task 4.5). Placeholder until that task is built.
class DiscoverySettingsScreen extends StatelessWidget {
  const DiscoverySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.discoverySettingsTitle)),
      body: const ComingSoonView(title: Strings.discoverySettingsTitle),
    );
  }
}
