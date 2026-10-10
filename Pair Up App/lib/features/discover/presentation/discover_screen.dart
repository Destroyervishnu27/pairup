import 'package:flutter/material.dart';

import '../../../app/strings.dart';
import '../../../widgets/coming_soon_view.dart';

/// Swipeable card stack (task 4.3). Placeholder until that task is built.
class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.discoverTitle)),
      body: const ComingSoonView(title: Strings.discoverTitle),
    );
  }
}
