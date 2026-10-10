import 'package:firebase_auth/firebase_auth.dart' show User, UserCredential;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pairup_app/app/app.dart';
import 'package:pairup_app/app/session.dart';
import 'package:pairup_app/features/notifications/application/push_service.dart';
import 'package:pairup_app/features/profile/application/photo_picker.dart';
import 'package:pairup_shared/pairup_shared.dart';

/// Scriptable [AuthRepository] for widget and controller tests.
class FakeAuthRepository implements AuthRepository {
  /// Thrown by the next sign-in call, then cleared.
  AuthFailureReason? nextFailure;

  final sentTo = <String>[];
  final resendTokens = <int?>[];
  final confirmedCodes = <String>[];
  int googleSignIns = 0;
  int appleSignIns = 0;
  int signOuts = 0;

  void _maybeFail() {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw AuthFailure(failure);
  }

  @override
  User? get currentUser => null;

  @override
  Stream<User?> authStateChanges() => Stream.value(null);

  @override
  Future<OtpRequestResult> verifyPhoneNumber(String phoneNumber, {int? resendToken}) async {
    _maybeFail();
    sentTo.add(phoneNumber);
    resendTokens.add(resendToken);
    return OtpSent(verificationId: 'verification-${sentTo.length}', resendToken: 7);
  }

  @override
  Future<UserCredential> confirmOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    _maybeFail();
    confirmedCodes.add(smsCode);
    return _NoCredential();
  }

  @override
  Future<UserCredential> signInWithGoogle() async {
    _maybeFail();
    googleSignIns++;
    return _NoCredential();
  }

  @override
  Future<UserCredential> signInWithApple() async {
    _maybeFail();
    appleSignIns++;
    return _NoCredential();
  }

  @override
  Future<AdminRole> signInAdmin({required String email, required String password}) =>
      throw UnimplementedError();

  @override
  Future<AdminRole?> adminRole({bool forceRefresh = false}) async => null;

  @override
  Future<void> signOut() async => signOuts++;
}

class _NoCredential implements UserCredential {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// Returns a fixed path instead of opening the gallery and cropper.
class FakePhotoPicker implements PhotoPicker {
  String? nextPath = '/tmp/photo.jpg';

  @override
  Future<String?> pickAndCrop() async => nextPath;
}

/// Pretends to upload photos and records deletions.
class FakeStorageRepository implements StorageRepository {
  PhotoUploadFailureReason? nextFailure;
  final deleted = <String>[];
  int _count = 0;

  @override
  Future<String> uploadProfilePhoto({required String uid, required String filePath}) async {
    final failure = nextFailure;
    nextFailure = null;
    if (failure != null) throw PhotoUploadFailure(failure);
    return 'https://example.com/$uid/${++_count}.jpg';
  }

  @override
  Future<void> deletePhoto(String downloadUrl) async => deleted.add(downloadUrl);
}

/// The whole app with Firebase replaced, pinned to the given session [status].
Widget testApp({
  required FakeAuthRepository auth,
  SessionStatus status = SessionStatus.signedOut,
  AdminSettings settings = const AdminSettings(),
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(auth),
      sessionStatusProvider.overrideWithValue(status),
      appSettingsProvider.overrideWithValue(AsyncData(settings)),
    ],
    child: const PairUpApp(),
  );
}

/// A device that refuses notification permission, so nothing is registered.
class NoPushGateway implements PushGateway {
  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> getToken() async => null;

  @override
  Stream<String> get onTokenRefresh => const Stream.empty();

  @override
  Stream<ForegroundPush> get onForegroundPush => const Stream.empty();

  @override
  Stream<Map<String, dynamic>> get onPushTapped => const Stream.empty();

  @override
  Future<void> show(ForegroundPush push) async {}
}

/// Replaces the real push gateway, which needs a device, in full-app tests.
final pushGatewayOverride = pushGatewayProvider.overrideWithValue(NoPushGateway());
