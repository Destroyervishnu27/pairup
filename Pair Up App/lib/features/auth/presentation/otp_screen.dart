import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

import '../../../app/strings.dart';
import '../application/auth_controller.dart';
import 'auth_error_text.dart';

/// Six-digit code entry with a 30-second resend timer.
///
/// On Android Firebase may read the SMS and sign in by itself; the router then
/// redirects away from this screen.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _timer;
  int _secondsLeft = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = AuthRepository.otpTimeout.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) timer.cancel();
      setState(() => _secondsLeft--);
    });
  }

  Future<void> _verify() async {
    final code = _controller.text;
    if (code.length != AuthController.otpLength) return;
    final ok = await ref.read(authControllerProvider.notifier).verifyCode(code);
    if (!ok && mounted) {
      _controller.clear();
      _focusNode.requestFocus();
    }
  }

  Future<void> _resend() async {
    final messenger = ScaffoldMessenger.of(context);
    final sent = await ref.read(authControllerProvider.notifier).resendCode();
    if (!sent || !mounted) return;
    _controller.clear();
    _startTimer();
    messenger.showSnackBar(const SnackBar(content: Text(Strings.codeResent)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final failure = auth.failure;
    final canResend = _secondsLeft <= 0 && !auth.isBusy;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Strings.otpTitle, style: PairUpTextStyles.heading),
              const SizedBox(height: 8),
              Text(Strings.otpSubtitle(auth.phoneNumber ?? ''), style: PairUpTextStyles.bodyMuted),
              const SizedBox(height: 28),
              _OtpBoxes(
                controller: _controller,
                focusNode: _focusNode,
                hasError: failure != null,
                onChanged: (value) {
                  if (failure != null) ref.read(authControllerProvider.notifier).clearFailure();
                  setState(() {});
                  if (value.length == AuthController.otpLength) _verify();
                },
              ),
              if (failure != null) ...[
                const SizedBox(height: 12),
                Text(
                  authErrorText(failure),
                  style: PairUpTextStyles.caption.copyWith(color: PairUpColors.error),
                ),
              ],
              const SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: canResend ? _resend : null,
                  child: Text(
                    _secondsLeft > 0 ? Strings.resendIn(_secondsLeft) : Strings.resendCode,
                  ),
                ),
              ),
              const Spacer(),
              PairUpGradientButton(
                label: Strings.verify,
                isLoading: auth.busy == AuthAction.verifyCode,
                onPressed: _controller.text.length == AuthController.otpLength ? _verify : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Six boxes drawn over one invisible text field, so paste, autofill and
/// backspace behave like a normal input.
class _OtpBoxes extends StatelessWidget {
  const _OtpBoxes({
    required this.controller,
    required this.focusNode,
    required this.hasError,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasError;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final code = controller.text;

    return Stack(
      children: [
        Row(
          children: [
            for (var i = 0; i < AuthController.otpLength; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: _OtpBox(
                  digit: i < code.length ? code[i] : '',
                  isFocused: focusNode.hasFocus && i == code.length,
                  hasError: hasError,
                ),
              ),
            ],
          ],
        ),
        Positioned.fill(
          child: Opacity(
            opacity: 0,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              enableInteractiveSelection: false,
              showCursor: false,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(AuthController.otpLength),
              ],
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }
}

class _OtpBox extends StatelessWidget {
  const _OtpBox({required this.digit, required this.isFocused, required this.hasError});

  final String digit;
  final bool isFocused;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? PairUpColors.error
        : isFocused
        ? PairUpColors.primary
        : PairUpColors.line;

    return Container(
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: PairUpColors.surface,
        borderRadius: BorderRadius.circular(PairUpTheme.inputRadius),
        border: Border.all(color: borderColor, width: isFocused || hasError ? 1.5 : 1),
      ),
      child: Text(digit, style: PairUpTextStyles.heading.copyWith(fontSize: 22)),
    );
  }
}
