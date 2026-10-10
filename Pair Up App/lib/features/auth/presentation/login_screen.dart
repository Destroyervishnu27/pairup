import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/session.dart';
import '../../../app/strings.dart';
import '../application/auth_controller.dart';
import 'auth_error_text.dart';

/// Welcome screen: brand gradient on top, sign-in buttons on a white sheet.
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    final banned = ref.watch(bannedNoticeProvider);
    // Apple sign-in is required on iOS when other social logins are offered.
    final showApple = defaultTargetPlatform == TargetPlatform.iOS;

    final failure = auth.failure;
    final message = banned
        ? Strings.bannedMessage
        : failure == null
        ? null
        : authErrorText(failure);

    return Scaffold(
      body: GradientBackground(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const PairUpLogo(size: 96, onGradient: true),
                        const SizedBox(height: 24),
                        Text(
                          Strings.appName,
                          style: PairUpTextStyles.wordmark.copyWith(
                            color: PairUpColors.onBrand,
                            fontSize: 36,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          Strings.tagline,
                          textAlign: TextAlign.center,
                          style: PairUpTextStyles.body.copyWith(color: PairUpColors.onBrand),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: PairUpColors.surface,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(PairUpTheme.sheetRadius),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (message != null) ...[
                        _ErrorBanner(message: message),
                        const SizedBox(height: 16),
                      ],
                      PairUpGradientButton(
                        label: Strings.continueWithPhone,
                        icon: Icons.phone_iphone_rounded,
                        onPressed: auth.isBusy
                            ? null
                            : () {
                                ref.read(bannedNoticeProvider.notifier).dismiss();
                                controller.clearFailure();
                                context.push(Routes.phone);
                              },
                      ),
                      const SizedBox(height: 12),
                      PairUpOutlineButton(
                        label: Strings.continueWithGoogle,
                        icon: Text('G', style: PairUpTextStyles.button),
                        isLoading: auth.busy == AuthAction.google,
                        onPressed: auth.isBusy ? null : controller.signInWithGoogle,
                      ),
                      if (showApple) ...[
                        const SizedBox(height: 12),
                        PairUpOutlineButton(
                          label: Strings.continueWithApple,
                          icon: const Icon(Icons.apple_rounded, size: 22),
                          foregroundColor: PairUpColors.onBrand,
                          backgroundColor: Colors.black,
                          borderColor: Colors.black,
                          isLoading: auth.busy == AuthAction.apple,
                          onPressed: auth.isBusy ? null : controller.signInWithApple,
                        ),
                      ],
                      const SizedBox(height: 16),
                      const _TermsText(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: PairUpColors.tint,
        borderRadius: BorderRadius.circular(PairUpTheme.inputRadius),
      ),
      child: Text(message, style: PairUpTextStyles.caption.copyWith(color: PairUpColors.error)),
    );
  }
}

class _TermsText extends StatelessWidget {
  const _TermsText();

  @override
  Widget build(BuildContext context) {
    final link = PairUpTextStyles.caption.copyWith(color: PairUpColors.primary);
    return Text.rich(
      TextSpan(
        text: Strings.termsPrefix,
        children: [
          TextSpan(text: Strings.terms, style: link),
          const TextSpan(text: Strings.termsJoin),
          TextSpan(text: Strings.privacyPolicy, style: link),
        ],
      ),
      textAlign: TextAlign.center,
      style: PairUpTextStyles.caption.copyWith(fontSize: 11),
    );
  }
}
