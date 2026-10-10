import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../app/analytics.dart';
import '../app/router.dart';
import '../app/strings.dart';
import '../features/matches/application/matches_providers.dart';
import '../features/notifications/application/push_service.dart';

/// Bottom navigation around the three main tabs: Discover, Matches, Profile.
///
/// It also opens the "It's a Match" screen when a match is created while the
/// app is open, and shows the unread count on the Matches tab.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  @override
  void initState() {
    super.initState();
    // Marks the user as recently active, which drives the "Online" label.
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    ref.read(userRepositoryProvider).touchLastActive(uid).ignore();
    // Asks for notification permission and saves this device's push token.
    ref.read(pushServiceProvider).register(uid).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final unread = ref.watch(unreadCountProvider);

    ref.listen(newMatchProvider, (_, matchId) {
      if (matchId == null) return;
      ref.read(newMatchProvider.notifier).markShown(matchId);
      ref.read(analyticsProvider).match();
      HapticFeedback.mediumImpact();
      context.push(Routes.match(matchId));
    });

    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: PairUpColors.surface,
          border: Border(top: BorderSide(color: PairUpColors.line)),
        ),
        child: BottomNavigationBar(
          currentIndex: shell.currentIndex,
          // Tapping the current tab again returns it to its first screen.
          onTap: (index) => shell.goBranch(index, initialLocation: index == shell.currentIndex),
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.style_outlined),
              activeIcon: Icon(Icons.style_rounded),
              label: Strings.tabDiscover,
            ),
            BottomNavigationBarItem(
              icon: _UnreadBadge(count: unread, child: const Icon(Icons.favorite_border_rounded)),
              activeIcon: _UnreadBadge(count: unread, child: const Icon(Icons.favorite_rounded)),
              label: Strings.tabMatches,
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: Strings.tabProfile,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Badge(
      isLabelVisible: count > 0,
      label: Text(count > 99 ? '99+' : '$count'),
      backgroundColor: PairUpColors.primary,
      textColor: PairUpColors.onBrand,
      child: child,
    );
  }
}
