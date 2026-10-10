import 'package:flutter/material.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../app/strings.dart';

/// Placeholder body for screens whose task has not been built yet.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return EmptyView(
      title: title,
      message: Strings.comingSoon,
      icon: Icons.construction_rounded,
    );
  }
}
