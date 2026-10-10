import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/strings.dart';
import '../application/account_controller.dart';

/// Notifications, pause, discovery filters, policies, log out and delete account.
class AccountSettingsScreen extends ConsumerWidget {
  const AccountSettingsScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(Strings.deleteAccountTitle),
        content: const Text(Strings.deleteAccountMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: PairUpColors.error),
            child: const Text(Strings.deleteAccountConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    // On success the session ends and the router returns to the login screen.
    final deleted = await ref.read(accountControllerProvider.notifier).deleteAccount();
    if (!deleted) {
      messenger.showSnackBar(const SnackBar(content: Text(Strings.deleteAccountError)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentUserProfileProvider).value;
    final private = ref.watch(currentPrivateProfileProvider).value;
    final isBusy = ref.watch(accountControllerProvider);
    final controller = ref.read(accountControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.accountSettingsTitle)),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              SwitchListTile(
                title: const Text(Strings.notifications),
                subtitle: const Text(Strings.notificationsHint),
                value: !(private?.notificationsMuted ?? false),
                onChanged: (enabled) => controller.setNotificationsEnabled(enabled),
              ),
              SwitchListTile(
                title: const Text(Strings.pauseAccount),
                subtitle: const Text(Strings.pauseAccountHint),
                value: !(profile?.isActive ?? true),
                onChanged: (paused) => controller.setPaused(paused),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.tune_rounded),
                title: const Text(Strings.discoverySettingsTitle),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(Routes.discoverySettings),
              ),
              const ListTile(
                leading: Icon(Icons.description_outlined),
                title: Text(Strings.terms),
                subtitle: Text(Strings.policyComingSoon),
              ),
              const ListTile(
                leading: Icon(Icons.privacy_tip_outlined),
                title: Text(Strings.privacyPolicy),
                subtitle: Text(Strings.policyComingSoon),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text(Strings.logOut),
                onTap: controller.signOut,
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded, color: PairUpColors.error),
                title: Text(
                  Strings.deleteAccount,
                  style: PairUpTextStyles.body.copyWith(
                    color: PairUpColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(Strings.deleteAccountHint),
                onTap: () => _confirmDelete(context, ref),
              ),
            ],
          ),
          if (isBusy)
            Positioned.fill(
              child: ColoredBox(
                color: PairUpColors.surface.withValues(alpha: 0.6),
                child: const LoadingView(),
              ),
            ),
        ],
      ),
    );
  }
}
