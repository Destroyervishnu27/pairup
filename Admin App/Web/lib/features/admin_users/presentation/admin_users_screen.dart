import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';

String _roleLabel(AdminRole role) => switch (role) {
  AdminRole.superAdmin => Strings.roleSuperAdmin,
  AdminRole.moderator => Strings.roleModerator,
  AdminRole.viewer => Strings.roleViewer,
};

/// SuperAdmin only: lists the accounts with an admin role and assigns roles.
class AdminAccountsScreen extends ConsumerStatefulWidget {
  const AdminAccountsScreen({super.key});

  @override
  ConsumerState<AdminAccountsScreen> createState() => _AdminAccountsScreenState();
}

class _AdminAccountsScreenState extends ConsumerState<AdminAccountsScreen> {
  final _email = TextEditingController();
  AdminRole _role = AdminRole.moderator;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  /// Assigns [role] to [email]; a null role removes admin access.
  Future<void> _setRole(String email, AdminRole? role) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(adminRepositoryProvider).setAdminRole(email: email, role: role);
      ref.invalidate(adminAccountsProvider);
      messenger.showSnackBar(const SnackBar(content: Text(Strings.roleChanged)));
    } on Exception {
      if (mounted) setState(() => _error = Strings.roleChangeError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _assign() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _error = Strings.adminEmailMissing);
      return;
    }
    await _setRole(email, _role);
    if (mounted && _error == null) _email.clear();
  }

  Future<void> _remove(AdminAccount account) async {
    final email = account.email;
    if (email == null) return;
    final confirmed = await confirmAdminAction(
      context,
      title: Strings.removeAccessTitle(email),
      message: Strings.removeAccessMessage,
      action: Strings.removeAccess,
    );
    if (confirmed && mounted) await _setRole(email, null);
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(adminAccountsProvider);
    final myUid = ref.watch(currentUidProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const AdminPageHeader(title: Strings.adminUsers, subtitle: Strings.adminUsersSubtitle),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AdminCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(Strings.addAdmin, style: PairUpTextStyles.title.copyWith(fontSize: 16)),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(labelText: Strings.adminEmail),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<AdminRole>(
                              initialValue: _role,
                              decoration: const InputDecoration(labelText: Strings.role),
                              items: [
                                for (final role in AdminRole.values)
                                  DropdownMenuItem(value: role, child: Text(_roleLabel(role))),
                              ],
                              onChanged: (role) => setState(() => _role = role ?? _role),
                            ),
                          ),
                        ],
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          _error!,
                          style: PairUpTextStyles.caption.copyWith(color: PairUpColors.error),
                        ),
                      ],
                      const SizedBox(height: 14),
                      PairUpGradientButton(
                        label: Strings.assignRole,
                        expand: false,
                        isLoading: _busy,
                        onPressed: _assign,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                accounts.when(
                  loading: () => const Padding(padding: EdgeInsets.all(32), child: LoadingView()),
                  error: (_, _) => ErrorView(
                    message: Strings.adminsError,
                    retryLabel: AdminStrings.tryAgain,
                    onRetry: () => ref.invalidate(adminAccountsProvider),
                  ),
                  data: (list) => list.isEmpty
                      ? Text(Strings.adminsEmpty, style: PairUpTextStyles.bodyMuted)
                      : AdminCard(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                          child: Column(
                            children: [
                              for (final account in list)
                                _AccountRow(
                                  account: account,
                                  // The Function refuses to demote the caller; hide the button.
                                  onRemove: account.uid == myUid || _busy
                                      ? null
                                      : () => _remove(account),
                                ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.account, required this.onRemove});

  final AdminAccount account;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final role = AdminRole.fromClaim(account.role);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              account.email ?? account.uid,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PairUpTextStyles.body,
            ),
          ),
          if (account.disabled) ...[
            const StatusPill(label: Strings.disabledAccount, color: PairUpColors.error),
            const SizedBox(width: 8),
          ],
          StatusPill(
            label: role == null ? account.role : _roleLabel(role),
            color: role == AdminRole.superAdmin ? PairUpColors.secondary : PairUpColors.muted,
          ),
          const SizedBox(width: 10),
          AdminActionButton(
            label: Strings.removeAccess,
            color: PairUpColors.error,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
