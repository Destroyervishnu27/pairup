import 'package:flutter/material.dart';

import '../../../app/strings.dart';
import '../../../widgets/coming_soon_view.dart';

/// "It's a Match" celebration (task 5.2). Placeholder until that task is built.
class MatchScreen extends StatelessWidget {
  const MatchScreen({super.key, required this.matchId});

  final String matchId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.matchTitle)),
      body: const ComingSoonView(title: Strings.matchTitle),
    );
  }
}
