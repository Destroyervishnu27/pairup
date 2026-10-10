import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/repository_providers.dart';
import '../services/auth_repository.dart';
import '../theme/pairup_colors.dart';
import '../theme/pairup_text_styles.dart';
import '../widgets/pairup_gradient_button.dart';
import '../widgets/pairup_logo.dart';
import 'admin_strings.dart';
import 'admin_widgets.dart';

/// Email and password sign-in for admins. Accounts without an admin role
/// claim are signed out again with a message.
class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = AdminStrings.loginMissing);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // On success the auth state changes and the app shows the admin shell.
      await ref
          .read(authRepositoryProvider)
          .signInAdmin(email: _email.text, password: _password.text);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = AdminStrings.authError(e.reason));
    } on Exception {
      if (mounted) setState(() => _error = AdminStrings.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: AdminCard(
              padding: const EdgeInsets.all(28),
              child: AutofillGroup(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PairUpLogo(size: 44, showWordmark: true),
                    const SizedBox(height: 24),
                    Text(AdminStrings.loginTitle, style: PairUpTextStyles.title),
                    const SizedBox(height: 4),
                    Text(AdminStrings.loginSubtitle, style: PairUpTextStyles.bodyMuted),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      decoration: const InputDecoration(labelText: AdminStrings.email),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _password,
                      obscureText: true,
                      autofillHints: const [AutofillHints.password],
                      decoration: const InputDecoration(labelText: AdminStrings.password),
                      onSubmitted: (_) => _signIn(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: PairUpTextStyles.caption.copyWith(color: PairUpColors.error),
                      ),
                    ],
                    const SizedBox(height: 22),
                    PairUpGradientButton(
                      label: AdminStrings.signIn,
                      isLoading: _busy,
                      onPressed: _signIn,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
