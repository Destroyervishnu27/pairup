import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_shared/pairup_shared.dart';

/// Sign-in method currently in progress, so the right button shows a spinner.
enum AuthAction { sendCode, verifyCode, google, apple }

/// State of the sign-in flow shared by the login, phone and OTP screens.
class AuthState {
  const AuthState({
    this.phoneNumber,
    this.verificationId,
    this.resendToken,
    this.busy,
    this.failure,
    this.codeSentCount = 0,
  });

  /// Number being verified, in E.164 form.
  final String? phoneNumber;
  final String? verificationId;
  final int? resendToken;

  /// The action in flight, or null when idle.
  final AuthAction? busy;

  /// Why the last action failed; cleared when the next one starts.
  final AuthFailureReason? failure;

  /// Increases each time a code is sent, so the OTP screen can restart its timer.
  final int codeSentCount;

  bool get isBusy => busy != null;

  AuthState copyWith({
    String? phoneNumber,
    String? verificationId,
    int? resendToken,
    AuthAction? Function()? busy,
    AuthFailureReason? Function()? failure,
    int? codeSentCount,
  }) {
    return AuthState(
      phoneNumber: phoneNumber ?? this.phoneNumber,
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
      busy: busy == null ? this.busy : busy(),
      failure: failure == null ? this.failure : failure(),
      codeSentCount: codeSentCount ?? this.codeSentCount,
    );
  }
}

/// Runs the sign-in flows. On success the auth state changes and the router
/// redirects, so the methods only report whether to move to the next screen.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  AuthRepository get _auth => ref.read(authRepositoryProvider);

  /// Number of digits in an Indian mobile number, without the country code.
  static const phoneDigits = 10;
  static const otpLength = 6;

  /// Builds the E.164 number from what the user typed, or null when it is invalid.
  static String? normalizePhone(String countryCode, String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length != phoneDigits || !RegExp(r'^[6-9]').hasMatch(digits)) return null;
    return '$countryCode$digits';
  }

  /// Texts a code to [phoneNumber]. Returns true when the OTP screen should open.
  Future<bool> sendCode(String phoneNumber) async {
    final isResend = phoneNumber == state.phoneNumber;
    final sent = await _run(AuthAction.sendCode, () async {
      final result = await _auth.verifyPhoneNumber(
        phoneNumber,
        resendToken: isResend ? state.resendToken : null,
      );
      if (result case OtpSent(:final verificationId, :final resendToken)) {
        state = state.copyWith(
          phoneNumber: phoneNumber,
          verificationId: verificationId,
          resendToken: resendToken,
          codeSentCount: state.codeSentCount + 1,
        );
      }
    });
    return sent && state.verificationId != null;
  }

  Future<bool> resendCode() async {
    final phone = state.phoneNumber;
    return phone != null && await sendCode(phone);
  }

  Future<bool> verifyCode(String smsCode) {
    final verificationId = state.verificationId;
    if (verificationId == null) return Future.value(false);
    return _run(
      AuthAction.verifyCode,
      () => _auth.confirmOtp(verificationId: verificationId, smsCode: smsCode),
    );
  }

  Future<bool> signInWithGoogle() => _run(AuthAction.google, _auth.signInWithGoogle);

  Future<bool> signInWithApple() => _run(AuthAction.apple, _auth.signInWithApple);

  void clearFailure() => state = state.copyWith(failure: () => null);

  Future<bool> _run(AuthAction action, Future<void> Function() body) async {
    if (state.isBusy) return false;
    state = state.copyWith(busy: () => action, failure: () => null);
    try {
      await body();
      state = state.copyWith(busy: () => null);
      return true;
    } on AuthFailure catch (e) {
      // A cancelled sign-in is not an error worth showing.
      state = state.copyWith(
        busy: () => null,
        failure: () => e.reason == AuthFailureReason.cancelled ? null : e.reason,
      );
      return false;
    } catch (_) {
      state = state.copyWith(busy: () => null, failure: () => AuthFailureReason.unknown);
      return false;
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(AuthController.new);
