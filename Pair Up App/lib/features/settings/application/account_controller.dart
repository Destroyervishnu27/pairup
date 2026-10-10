import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/sign_out.dart';
import '../../notifications/application/push_service.dart';

/// Account-level actions from the settings screen. The state is true while a
/// slow action (log out, delete account) is running.
class AccountController extends Notifier<bool> {
  @override
  bool build() => false;

  String? get _uid => ref.read(currentUidProvider);

  /// Switches push notifications on or off for this account.
  Future<void> setNotificationsEnabled(bool enabled) async {
    final uid = _uid;
    if (uid == null) return;
    await ref.read(userRepositoryProvider).setNotificationsMuted(uid, muted: !enabled);
  }

  /// Pauses or resumes the account; paused profiles are hidden from Discover.
  Future<void> setPaused(bool paused) async {
    final uid = _uid;
    if (uid == null) return;
    await ref.read(userRepositoryProvider).setActive(uid, isActive: !paused);
  }

  Future<void> signOut() async {
    state = true;
    try {
      await ref.read(signOutProvider)();
    } finally {
      state = false;
    }
  }

  /// Permanently deletes the account and all its data, then signs out.
  /// Returns false when the deletion could not be completed.
  Future<bool> deleteAccount() async {
    state = true;
    try {
      // Stop listening for pushes before the account disappears.
      await ref.read(pushServiceProvider).unregister();
      await ref.read(accountRepositoryProvider).deleteMyAccount();
      // The Auth user is gone; clear the local session too.
      await ref.read(authRepositoryProvider).signOut();
      return true;
    } on Exception {
      return false;
    } finally {
      state = false;
    }
  }
}

final accountControllerProvider = NotifierProvider<AccountController, bool>(AccountController.new);
