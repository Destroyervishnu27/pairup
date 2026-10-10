import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

/// Bottom tab bar of the admin mobile app: Home, Users, Reports, More.
/// The Reports tab carries the number of open reports.
class AdminTabShell extends ConsumerWidget {
  const AdminTabShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final openReports = ref.watch(reportsByStatusProvider(ReportStatus.open)).value?.length ?? 0;

    Widget reportsIcon(IconData icon) => Badge(
      isLabelVisible: openReports > 0,
      label: Text(openReports > 99 ? '99+' : '$openReports'),
      backgroundColor: PairUpColors.error,
      textColor: PairUpColors.onBrand,
      child: Icon(icon),
    );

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
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: AdminStrings.home,
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.people_alt_outlined),
              activeIcon: Icon(Icons.people_alt_rounded),
              label: AdminStrings.users,
            ),
            BottomNavigationBarItem(
              icon: reportsIcon(Icons.flag_outlined),
              activeIcon: reportsIcon(Icons.flag_rounded),
              label: AdminStrings.reports,
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.more_horiz_rounded),
              label: AdminStrings.more,
            ),
          ],
        ),
      ),
    );
  }
}
