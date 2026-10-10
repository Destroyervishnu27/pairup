import 'package:flutter/material.dart';

import '../../../app/strings.dart';
import '../../../widgets/coming_soon_view.dart';

/// Another user's full profile (task 4.4). Placeholder until that task is built.
class ProfileDetailScreen extends StatelessWidget {
  const ProfileDetailScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.profileDetailTitle)),
      body: const ComingSoonView(title: Strings.profileDetailTitle),
    );
  }
}
