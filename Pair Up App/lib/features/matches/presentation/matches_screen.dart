import 'package:flutter/material.dart';

import '../../../app/strings.dart';
import '../../../widgets/coming_soon_view.dart';

/// New matches and conversations (task 5.3). Placeholder until that task is built.
class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.matchesTitle)),
      body: const ComingSoonView(title: Strings.matchesTitle),
    );
  }
}
