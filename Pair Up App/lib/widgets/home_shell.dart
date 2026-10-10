import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../app/strings.dart';

/// Bottom navigation around the three main tabs: Discover, Matches, Profile.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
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
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.style_outlined),
              activeIcon: Icon(Icons.style_rounded),
              label: Strings.tabDiscover,
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border_rounded),
              activeIcon: Icon(Icons.favorite_rounded),
              label: Strings.tabMatches,
            ),
            BottomNavigationBarItem(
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
