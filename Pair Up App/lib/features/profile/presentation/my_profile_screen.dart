import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';
import '../../../widgets/coming_soon_view.dart';

/// The user's own profile (task 7.4). Placeholder until that task is built;
/// it already offers log out so the auth flow can be exercised.
class MyProfileScreen extends ConsumerWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.profileTitle),
        actions: [
          TextButton(
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
            child: const Text(Strings.logOut),
          ),
        ],
      ),
      body: const ComingSoonView(title: Strings.profileTitle),
    );
  }
}
