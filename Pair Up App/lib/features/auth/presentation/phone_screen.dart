import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/router.dart';
import '../../../app/strings.dart';
import '../application/auth_controller.dart';
import 'auth_error_text.dart';

/// Asks for the mobile number (+91 by default) and sends the OTP.
class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _controller = TextEditingController();
  bool _showInvalid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final phone = AuthController.normalizePhone(Strings.phoneCountryCode, _controller.text);
    setState(() => _showInvalid = phone == null);
    if (phone == null) return;

    final sent = await ref.read(authControllerProvider.notifier).sendCode(phone);
    if (sent && mounted) context.push(Routes.otp);
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final failure = auth.failure;
    final error = _showInvalid
        ? Strings.phoneInvalid
        : failure == null
        ? null
        : authErrorText(failure);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Strings.phoneTitle, style: PairUpTextStyles.heading),
              const SizedBox(height: 8),
              Text(Strings.phoneSubtitle, style: PairUpTextStyles.bodyMuted),
              const SizedBox(height: 28),
              TextField(
                controller: _controller,
                autofocus: true,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(AuthController.phoneDigits),
                ],
                style: PairUpTextStyles.title,
                onChanged: (_) {
                  if (_showInvalid) setState(() => _showInvalid = false);
                },
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  hintText: Strings.phoneHint,
                  errorText: error,
                  errorMaxLines: 2,
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 8),
                    child: Text(Strings.phoneCountryCode, style: PairUpTextStyles.title),
                  ),
                  prefixIconConstraints: const BoxConstraints(),
                ),
              ),
              const Spacer(),
              PairUpGradientButton(
                label: Strings.sendCode,
                isLoading: auth.busy == AuthAction.sendCode,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
