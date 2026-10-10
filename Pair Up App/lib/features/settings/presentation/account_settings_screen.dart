import 'package:flutter/material.dart';

import '../../../app/strings.dart';
import '../../../widgets/coming_soon_view.dart';

/// Notifications, pause, logout and delete account (task 7.4). Placeholder until that task is built.
class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.accountSettingsTitle)),
      body: const ComingSoonView(title: Strings.accountSettingsTitle),
    );
  }
}
