import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_user.dart';
import '../providers/admin_providers.dart';
import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';
import '../widgets/pairup_avatar.dart';
import '../widgets/state_views.dart';
import 'admin_strings.dart';
import 'admin_user_detail_screen.dart';
import 'admin_widgets.dart';

/// Newest users, with a search by first name. Tap a user to moderate them.
class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    // Wait for a pause in typing before querying.
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _query = text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final users = _query.isEmpty
        ? ref.watch(adminUsersProvider)
        : ref.watch(adminUserSearchProvider(_query));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AdminPageHeader(title: AdminStrings.users),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: TextField(
                  controller: _search,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    hintText: AdminStrings.searchUsers,
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                  onChanged: _onSearchChanged,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: users.when(
            loading: () => const LoadingView(),
            error: (_, _) => const ErrorView(message: AdminStrings.usersError),
            data: (list) => list.isEmpty
                ? const EmptyView(title: AdminStrings.usersEmpty, icon: Icons.person_search_outlined)
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) => Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: _UserTile(user: list[index]),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Status pills for a user, most serious first.
List<Widget> userStatusPills(AppUser user) => [
  if (user.isBanned)
    const StatusPill(label: AdminStrings.banned, color: PairUpColors.error)
  else if (!user.profileComplete)
    const StatusPill(label: AdminStrings.incomplete, color: PairUpColors.muted)
  else if (!user.isActive)
    const StatusPill(label: AdminStrings.paused, color: PairUpColors.superLike)
  else
    const StatusPill(label: AdminStrings.active, color: PairUpColors.success),
  if (user.isVerified) const StatusPill(label: AdminStrings.verified, color: PairUpColors.secondary),
];

class _UserTile extends StatelessWidget {
  const _UserTile({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final details = [
      if (user.age > 0) '${user.age}',
      if ((user.city ?? '').isNotEmpty) user.city!,
    ].join(' · ');

    return Material(
      color: PairUpColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: PairUpColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => AdminUserDetailScreen(uid: user.id)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              PairUpAvatar(imageUrl: user.primaryPhoto, name: user.name, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name.isEmpty ? user.id : user.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PairUpTextStyles.title.copyWith(fontSize: 15),
                    ),
                    if (details.isNotEmpty) Text(details, style: PairUpTextStyles.caption),
                  ],
                ),
              ),
              Wrap(spacing: 6, children: userStatusPills(user)),
            ],
          ),
        ),
      ),
    );
  }
}
