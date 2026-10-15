import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/strings.dart';
import '../../../app/time_format.dart';
import '../application/matches_providers.dart';

/// New matches in a row on top, conversations with unread badges below.
class MatchesScreen extends ConsumerWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider);
    final matches = ref.watch(matchesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(Strings.matchesTitle, style: PairUpTextStyles.heading)),
      body: matches.when(
        loading: () => const LoadingView(),
        error: (_, _) => ErrorView(
          message: Strings.matchesError,
          retryLabel: Strings.tryAgain,
          onRetry: () => ref.invalidate(matchesProvider),
        ),
        data: (list) {
          // Chats the user deleted stay out of the list until a new message.
          final visible = uid == null
              ? <Match>[]
              : [
                  for (final match in list)
                    if (!match.isHiddenFor(uid)) match,
                ];
          if (uid == null || visible.isEmpty) {
            return EmptyView(
              title: Strings.matchesEmptyTitle,
              message: Strings.matchesEmptyMessage,
              actionLabel: Strings.matchesEmptyAction,
              onAction: () => context.go(Routes.discover),
            );
          }

          final fresh = [
            for (final match in visible)
              if (match.isNew) match,
          ];
          final conversations = [
            for (final match in visible)
              if (!match.isNew) match,
          ];

          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              if (fresh.isNotEmpty) ...[
                const _SectionLabel(Strings.newMatches),
                SizedBox(
                  height: 104,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: fresh.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 14),
                    itemBuilder: (_, index) => _NewMatchTile(match: fresh[index], uid: uid),
                  ),
                ),
              ],
              const _SectionLabel(Strings.messages),
              if (conversations.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text(Strings.noConversations, style: PairUpTextStyles.bodyMuted),
                )
              else
                for (final match in conversations) _ConversationTile(match: match, uid: uid),
            ],
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Text(label.toUpperCase(), style: PairUpTextStyles.overline),
    );
  }
}

/// A match with no messages yet: ringed avatar and first name.
class _NewMatchTile extends ConsumerWidget {
  const _NewMatchTile({required this.match, required this.uid});

  final Match match;
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final other = ref.watch(userProfileProvider(match.otherUid(uid))).value;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push(Routes.chat(match.id)),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            PairUpAvatar(
              imageUrl: other?.primaryPhoto,
              name: other?.name,
              size: 60,
              showRing: true,
            ),
            const SizedBox(height: 6),
            Text(
              other?.name ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PairUpTextStyles.caption.copyWith(color: PairUpColors.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// A conversation row: avatar, name, last message, time and unread badge.
class _ConversationTile extends ConsumerWidget {
  const _ConversationTile({required this.match, required this.uid});

  final Match match;
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final other = ref.watch(userProfileProvider(match.otherUid(uid))).value;
    final unread = match.unreadFor(uid);
    final lastAt = match.lastMessageAt;

    return InkWell(
      onTap: () => context.push(Routes.chat(match.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            PairUpAvatar(imageUrl: other?.primaryPhoto, name: other?.name, size: 54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    other?.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PairUpTextStyles.title.copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    match.lastMessage ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: unread > 0
                        ? PairUpTextStyles.body.copyWith(fontWeight: FontWeight.w600)
                        : PairUpTextStyles.bodyMuted,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (lastAt != null)
                  Text(TimeFormat.listTime(lastAt), style: PairUpTextStyles.caption),
                const SizedBox(height: 6),
                if (unread > 0)
                  Container(
                    constraints: const BoxConstraints(minWidth: 22),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: PairUpColors.primary,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      unread > 99 ? '99+' : '$unread',
                      textAlign: TextAlign.center,
                      style: PairUpTextStyles.caption.copyWith(
                        color: PairUpColors.onBrand,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
