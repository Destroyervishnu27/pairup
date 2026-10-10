import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Why a sign-in attempt failed. Apps map each value to a user-facing string.
enum AuthFailureReason {
  invalidPhoneNumber,
  invalidCode,
  codeExpired,
  tooManyRequests,
  network,
  cancelled,
  userDisabled,
  wrongCredentials,
  notAnAdmin,
  unknown,
}

/// Thrown by [AuthRepository] for every failed sign-in.
class AuthFailure implements Exception {
  const AuthFailure(this.reason);

  final AuthFailureReason reason;

  factory AuthFailure.fromFirebase(FirebaseAuthException e) => AuthFailure(switch (e.code) {
    'invalid-phone-number' || 'missing-phone-number' => AuthFailureReason.invalidPhoneNumber,
    'invalid-verification-code' ||
    'missing-verification-code' ||
    'invalid-verification-id' => AuthFailureReason.invalidCode,
    'session-expired' || 'code-expired' => AuthFailureReason.codeExpired,
    'too-many-requests' || 'quota-exceeded' => AuthFailureReason.tooManyRequests,
    'network-request-failed' => AuthFailureReason.network,
    'user-disabled' => AuthFailureReason.userDisabled,
    'wrong-password' ||
    'user-not-found' ||
    'invalid-credential' ||
    'invalid-email' => AuthFailureReason.wrongCredentials,
    'canceled' || 'web-context-canceled' || 'popup-closed-by-user' => AuthFailureReason.cancelled,
    _ => AuthFailureReason.unknown,
  });

  @override
  String toString() => 'AuthFailure(${reason.name})';
}

/// Admin roles carried in the `role` custom claim.
enum AdminRole {
  superAdmin,
  moderator,
  viewer;

  static AdminRole? fromClaim(Object? claim) {
    for (final role in values) {
      if (role.name == claim) return role;
    }
    return null;
  }

  /// Can act on users, reports, verifications and photo review.
  bool get canModerate => this != AdminRole.viewer;

  /// Can manage settings and other admins.
  bool get isSuperAdmin => this == AdminRole.superAdmin;
}

/// Result of asking Firebase to text a code to a phone number.
sealed class PhoneVerification {
  const PhoneVerification();
}

/// The SMS was sent; ask the user for the code.
class PhoneCodeSent extends PhoneVerification {
  const PhoneCodeSent({required this.verificationId, this.resendToken});

  final String verificationId;

  /// Pass back to [AuthRepository.verifyPhoneNumber] to resend the code.
  final int? resendToken;
}

/// Android read the SMS itself and the user is already signed in.
class PhoneAutoVerified extends PhoneVerification {
  const PhoneAutoVerified();
}

/// Sign-in with Phone OTP, Google, Apple (users) and email/password (admins).
class AuthRepository {
  AuthRepository(this._auth, {GoogleSignIn? googleSignIn})
    : _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  Future<void>? _googleInitialized;

  /// How long Android waits to auto-read the SMS; also the resend cooldown.
  static const otpTimeout = Duration(seconds: 30);

  User? get currentUser => _auth.currentUser;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Sends an OTP to [phoneNumber] (E.164, e.g. `+919876543210`).
  ///
  /// Completes with [PhoneCodeSent], or [PhoneAutoVerified] when Android signs
  /// the user in without them typing the code.
  Future<PhoneVerification> verifyPhoneNumber(String phoneNumber, {int? resendToken}) {
    final completer = Completer<PhoneVerification>();

    void fail(Object error) {
      if (!completer.isCompleted) completer.completeError(error);
    }

    _auth
        .verifyPhoneNumber(
          phoneNumber: phoneNumber,
          timeout: otpTimeout,
          forceResendingToken: resendToken,
          verificationCompleted: (credential) async {
            try {
              await _auth.signInWithCredential(credential);
              if (!completer.isCompleted) completer.complete(const PhoneAutoVerified());
            } on FirebaseAuthException catch (e) {
              fail(AuthFailure.fromFirebase(e));
            }
          },
          verificationFailed: (e) => fail(AuthFailure.fromFirebase(e)),
          codeSent: (verificationId, token) {
            if (!completer.isCompleted) {
              completer.complete(
                PhoneCodeSent(verificationId: verificationId, resendToken: token),
              );
            }
          },
          codeAutoRetrievalTimeout: (_) {},
        )
        .catchError((Object e) {
          fail(e is FirebaseAuthException ? AuthFailure.fromFirebase(e) : e);
        });

    return completer.future;
  }

  /// Signs in with the code the user typed.
  Future<UserCredential> confirmOtp({required String verificationId, required String smsCode}) {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return _guard(() => _auth.signInWithCredential(credential));
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      await (_googleInitialized ??= _googleSignIn.initialize());
      final account = await _googleSignIn.authenticate();
      final credential = GoogleAuthProvider.credential(idToken: account.authentication.idToken);
      return await _auth.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      throw AuthFailure(
        e.code == GoogleSignInExceptionCode.canceled
            ? AuthFailureReason.cancelled
            : AuthFailureReason.unknown,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebase(e);
    }
  }

  /// Uses Firebase's native Apple flow; only offered on iOS.
  Future<UserCredential> signInWithApple() {
    final provider = AppleAuthProvider()
      ..addScope('email')
      ..addScope('name');
    return _guard(() => _auth.signInWithProvider(provider));
  }

  /// Admin sign-in. Throws [AuthFailureReason.notAnAdmin] and signs out again
  /// when the account has no admin role claim.
  Future<AdminRole> signInAdmin({required String email, required String password}) async {
    await _guard(() => _auth.signInWithEmailAndPassword(email: email.trim(), password: password));
    final role = await adminRole(forceRefresh: true);
    if (role == null) {
      await signOut();
      throw const AuthFailure(AuthFailureReason.notAnAdmin);
    }
    return role;
  }

  /// The admin role in the current user's id token, or null for normal users.
  ///
  /// Pass [forceRefresh] after a role change, because claims are cached in the token.
  Future<AdminRole?> adminRole({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final token = await user.getIdTokenResult(forceRefresh);
    return AdminRole.fromClaim(token.claims?['role']);
  }

  Future<void> signOut() async {
    final usedGoogle =
        _auth.currentUser?.providerData.any((p) => p.providerId == GoogleAuthProvider.PROVIDER_ID) ??
        false;
    await _auth.signOut();
    if (usedGoogle && _googleInitialized != null) {
      // Lets the user pick another Google account next time.
      await _googleSignIn.signOut();
    }
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.fromFirebase(e);
    }
  }
}
