import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';

/// Looks up matches by user ID or match ID, and lets a moderator deactivate one.
class MatchesScreen extends ConsumerStatefulWidget {
  const MatchesScreen({super.key});

  @override
  ConsumerState<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends ConsumerState<MatchesScreen> {
  final _query = TextEditingController();
  Future<List<Match>>? _results;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  /// A match ID contains an underscore between two uids; anything else is a user ID.
  Future<List<Match>> _lookup(String text) async {
    final admin = ref.read(adminRepositoryProvider);
    if (text.contains('_')) {
      final match = await admin.getMatch(text);
      return [?match];
    }
    return admin.matchesOf(text);
  }

  void _search() {
    final text = _query.text.trim();
    if (text.isEmpty) return;
    setState(() => _results = _lookup(text));
  }

  @override
  Widget build(BuildContext context) {
    final canModerate = ref.watch(adminRoleProvider).value?.canModerate ?? false;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AdminPageHeader(title: Strings.matches, subtitle: Strings.matchesSubtitle),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _query,
                    decoration: const InputDecoration(hintText: Strings.matchLookupHint),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 10),
                PairUpGradientButton(label: Strings.search, expand: false, onPressed: _search),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _results == null
                ? const EmptyView(title: Strings.matchesPrompt, icon: Icons.search_rounded)
                : FutureBuilder<List<Match>>(
                    future: _results,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState != ConnectionState.done) {
                        return const LoadingView();
                      }
                      if (snapshot.hasError) {
                        return const ErrorView(message: AdminStrings.genericError);
                      }
                      final matches = snapshot.data ?? const [];
                      if (matches.isEmpty) {
                        return const EmptyView(
                          title: Strings.matchesNone,
                          icon: Icons.heart_broken_outlined,
                        );
                      }
                      return ListView.separated(
                        itemCount: matches.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, index) => Align(
                          alignment: Alignment.centerLeft,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: _MatchCard(
                              match: matches[index],
                              canModerate: canModerate,
                              onChanged: _search,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MatchCard extends ConsumerWidget {
  const _MatchCard({required this.match, required this.canModerate, required this.onChanged});

  final Match match;
  final bool canModerate;

  /// Refreshes the list after a match was deactivated.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = [
      for (final uid in match.users) ref.watch(userProfileProvider(uid)).value?.name ?? uid,
    ];
    final first = names.isNotEmpty ? names.first : '';
    final second = names.length > 1 ? names[1] : '';

    Future<void> deactivate() async {
      final confirmed = await confirmAdminAction(
        context,
        title: Strings.deactivateTitle(first, second),
        message: Strings.deactivateMessage,
        action: Strings.deactivate,
      );
      if (!confirmed || !context.mounted) return;
      await runAdminAction(
        context,
        () => ref.read(adminRepositoryProvider).deactivateMatch(match.id),
      );
      onChanged();
    }

    return AdminCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$first & $second', style: PairUpTextStyles.title.copyWith(fontSize: 16)),
                const SizedBox(height: 2),
                Text(
                  match.lastMessage ?? Strings.noMessagesYet,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: PairUpTextStyles.bodyMuted,
                ),
                const SizedBox(height: 4),
                SelectableText(match.id, style: PairUpTextStyles.caption),
              ],
            ),
          ),
          const SizedBox(width: 12),
          StatusPill(
            label: match.isActive ? Strings.matchActive : Strings.matchEnded,
            color: match.isActive ? PairUpColors.success : PairUpColors.muted,
          ),
          if (canModerate && match.isActive) ...[
            const SizedBox(width: 10),
            AdminActionButton(
              label: Strings.deactivate,
              color: PairUpColors.error,
              onPressed: deactivate,
            ),
          ],
        ],
      ),
    );
  }
}
