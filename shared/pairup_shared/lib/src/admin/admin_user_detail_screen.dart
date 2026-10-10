import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../providers/repository_providers.dart';
import '../providers/session_providers.dart';
import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';
import '../widgets/pairup_avatar.dart';
import '../widgets/pairup_chip.dart';
import '../widgets/state_views.dart';
import 'admin_strings.dart';
import 'admin_users_screen.dart';
import 'admin_widgets.dart';

/// One user's profile and photos, with suspend, ban, reset verification and
/// delete for moderators.
class AdminUserDetailScreen extends ConsumerWidget {
  const AdminUserDetailScreen({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider(uid));
    final canModerate = ref.watch(adminRoleProvider).value?.canModerate ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(profile.value?.name ?? AdminStrings.users)),
      body: profile.when(
        loading: () => const LoadingView(),
        error: (_, _) => const ErrorView(message: AdminStrings.usersError),
        data: (user) => user == null
            ? const EmptyView(title: AdminStrings.userNotFound, icon: Icons.person_off_outlined)
            : _Body(user: user, canModerate: canModerate),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.user, required this.canModerate});

  final AppUser user;
  final bool canModerate;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final navigator = Navigator.of(context);
    final confirmed = await confirmAdminAction(
      context,
      title: AdminStrings.deleteUserTitle(user.name),
      message: AdminStrings.deleteUserMessage,
      action: AdminStrings.delete,
    );
    if (!confirmed || !context.mounted) return;
    await runAdminAction(context, () => ref.read(adminRepositoryProvider).deleteUser(user.id));
    if (navigator.canPop()) navigator.pop();
  }

  Future<void> _toggleBan(BuildContext context, WidgetRef ref) async {
    if (!user.isBanned) {
      final confirmed = await confirmAdminAction(
        context,
        title: AdminStrings.banConfirmTitle(user.name),
        message: AdminStrings.banConfirmMessage,
        action: AdminStrings.ban,
      );
      if (!confirmed || !context.mounted) return;
    }
    await runAdminAction(
      context,
      () => ref.read(adminRepositoryProvider).banUser(user.id, banned: !user.isBanned),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.read(adminRepositoryProvider);
    final details = [
      if (user.age > 0) '${user.age}',
      if ((user.job ?? '').isNotEmpty) user.job!,
      if ((user.city ?? '').isNotEmpty) user.city!,
    ].join(' · ');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          PairUpAvatar(imageUrl: user.primaryPhoto, name: user.name, size: 64),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user.name, style: PairUpTextStyles.title),
                                if (details.isNotEmpty)
                                  Text(details, style: PairUpTextStyles.bodyMuted),
                                const SizedBox(height: 6),
                                Wrap(spacing: 6, runSpacing: 6, children: userStatusPills(user)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SelectableText(AdminStrings.userId(user.id), style: PairUpTextStyles.caption),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AdminCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AdminStrings.photos.toUpperCase(), style: PairUpTextStyles.overline),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 150,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: user.photos.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, index) => ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: AspectRatio(
                              aspectRatio: 4 / 5,
                              child: CachedNetworkImage(
                                imageUrl: user.photos[index],
                                fit: BoxFit.cover,
                                placeholder: (_, _) => const ColoredBox(color: PairUpColors.tint),
                                errorWidget: (_, _, _) =>
                                    const ColoredBox(color: PairUpColors.tint),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(AdminStrings.bio.toUpperCase(), style: PairUpTextStyles.overline),
                      const SizedBox(height: 6),
                      Text(
                        user.bio.isEmpty ? AdminStrings.noBio : user.bio,
                        style: user.bio.isEmpty ? PairUpTextStyles.bodyMuted : PairUpTextStyles.body,
                      ),
                      if (user.interests.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text(AdminStrings.interests.toUpperCase(), style: PairUpTextStyles.overline),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [for (final i in user.interests) PairUpChip(label: i)],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (canModerate)
                  AdminCard(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AdminActionButton(
                          label: user.isActive ? AdminStrings.suspend : AdminStrings.restore,
                          color: PairUpColors.superLike,
                          onPressed: user.isBanned
                              ? null
                              : () => runAdminAction(
                                  context,
                                  () => admin.setSuspended(user.id, suspended: user.isActive),
                                ),
                        ),
                        AdminActionButton(
                          label: user.isBanned ? AdminStrings.unban : AdminStrings.ban,
                          color: PairUpColors.error,
                          filled: !user.isBanned,
                          onPressed: () => _toggleBan(context, ref),
                        ),
                        if (user.isVerified)
                          AdminActionButton(
                            label: AdminStrings.resetVerification,
                            color: PairUpColors.secondary,
                            onPressed: () =>
                                runAdminAction(context, () => admin.resetVerification(user.id)),
                          ),
                        AdminActionButton(
                          label: AdminStrings.deleteUser,
                          color: PairUpColors.error,
                          onPressed: () => _delete(context, ref),
                        ),
                      ],
                    ),
                  )
                else
                  Text(AdminStrings.noPermission, style: PairUpTextStyles.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
