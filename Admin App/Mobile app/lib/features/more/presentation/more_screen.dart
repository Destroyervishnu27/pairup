import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/strings.dart';

/// The More tab: the remaining moderation queues and the account.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  static String _roleLabel(AdminRole role) => switch (role) {
    AdminRole.superAdmin => Strings.roleSuperAdmin,
    AdminRole.moderator => Strings.roleModerator,
    AdminRole.viewer => Strings.roleViewer,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(adminRoleProvider).value;
    final verifications = ref.watch(pendingVerificationsProvider).value?.length ?? 0;
    final photos = ref.watch(pendingPhotoReviewsProvider).value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const PairUpLogo(size: 30),
            const SizedBox(width: 10),
            Text(AdminStrings.more, style: PairUpTextStyles.heading.copyWith(fontSize: 22)),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(Strings.moderation.toUpperCase(), style: PairUpTextStyles.overline),
          const SizedBox(height: 8),
          AdminCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _QueueTile(
                  icon: Icons.verified_outlined,
                  label: AdminStrings.verifications,
                  count: verifications,
                  onTap: () => context.push(Routes.verifications),
                ),
                const Divider(),
                _QueueTile(
                  icon: Icons.photo_library_outlined,
                  label: AdminStrings.photoReview,
                  count: photos,
                  onTap: () => context.push(Routes.photoReview),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(Strings.webOnlyNote, style: PairUpTextStyles.caption),
          const SizedBox(height: 24),
          Text(Strings.account.toUpperCase(), style: PairUpTextStyles.overline),
          const SizedBox(height: 8),
          AdminCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                if (role != null) ...[
                  ListTile(
                    leading: const Icon(Icons.badge_outlined),
                    title: Text(Strings.signedInAs(_roleLabel(role))),
                  ),
                  const Divider(),
                ],
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: PairUpColors.error),
                  title: Text(
                    AdminStrings.signOut,
                    style: PairUpTextStyles.body.copyWith(color: PairUpColors.error),
                  ),
                  onTap: () => ref.read(authRepositoryProvider).signOut(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueTile extends StatelessWidget {
  const _QueueTile({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count > 0) StatusPill(label: '$count', color: PairUpColors.error),
          const Icon(Icons.chevron_right_rounded, color: PairUpColors.muted),
        ],
      ),
      onTap: onTap,
    );
  }
}
