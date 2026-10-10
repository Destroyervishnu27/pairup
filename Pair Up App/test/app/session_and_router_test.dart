import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_app/app/router.dart';
import 'package:pairup_app/app/session.dart';
import 'package:pairup_shared/pairup_shared.dart';

void main() {
  group('sessionStatusFrom', () {
    SessionStatus status({
      bool authLoading = false,
      bool signedIn = true,
      bool profileLoading = false,
      AppUser? profile,
    }) {
      return sessionStatusFrom(
        authLoading: authLoading,
        signedIn: signedIn,
        profileLoading: profileLoading,
        profile: profile,
      );
    }

    test('is loading while auth or the profile loads', () {
      expect(status(authLoading: true), SessionStatus.loading);
      expect(status(profileLoading: true), SessionStatus.loading);
    });

    test('is signed out without a user, even if a profile is still loading', () {
      expect(status(signedIn: false, profileLoading: true), SessionStatus.signedOut);
    });

    test('needs onboarding with no profile or an incomplete one', () {
      expect(status(), SessionStatus.needsOnboarding);
      expect(status(profile: const AppUser(id: 'u1')), SessionStatus.needsOnboarding);
    });

    test('is ready with a complete profile', () {
      expect(
        status(profile: const AppUser(id: 'u1', profileComplete: true)),
        SessionStatus.ready,
      );
    });

    test('is banned when the profile is banned, complete or not', () {
      expect(
        status(profile: const AppUser(id: 'u1', profileComplete: true, isBanned: true)),
        SessionStatus.banned,
      );
      expect(status(profile: const AppUser(id: 'u1', isBanned: true)), SessionStatus.banned);
    });
  });

  group('redirectFor', () {
    String? go(SessionStatus status, String location) =>
        redirectFor(status: status, location: location);

    test('loading sends everything to the splash screen', () {
      expect(go(SessionStatus.loading, Routes.discover), Routes.splash);
      expect(go(SessionStatus.loading, Routes.splash), isNull);
    });

    test('signed out users can only see the login routes', () {
      expect(go(SessionStatus.signedOut, Routes.splash), Routes.login);
      expect(go(SessionStatus.signedOut, Routes.discover), Routes.login);
      expect(go(SessionStatus.signedOut, Routes.chat('a_b')), Routes.login);
      expect(go(SessionStatus.signedOut, Routes.login), isNull);
      expect(go(SessionStatus.signedOut, Routes.phone), isNull);
      expect(go(SessionStatus.signedOut, Routes.otp), isNull);
    });

    test('banned users are sent to login', () {
      expect(go(SessionStatus.banned, Routes.discover), Routes.login);
      expect(go(SessionStatus.banned, Routes.login), isNull);
    });

    test('an incomplete profile is held in onboarding', () {
      expect(go(SessionStatus.needsOnboarding, Routes.otp), Routes.onboarding);
      expect(go(SessionStatus.needsOnboarding, Routes.discover), Routes.onboarding);
      expect(go(SessionStatus.needsOnboarding, Routes.onboarding), isNull);
      expect(go(SessionStatus.needsOnboarding, Routes.location), isNull);
    });

    test('a ready user leaves splash, login and onboarding for Discover', () {
      expect(go(SessionStatus.ready, Routes.splash), Routes.discover);
      expect(go(SessionStatus.ready, Routes.otp), Routes.discover);
      expect(go(SessionStatus.ready, Routes.location), Routes.discover);
    });

    test('a ready user stays on app routes', () {
      expect(go(SessionStatus.ready, Routes.discover), isNull);
      expect(go(SessionStatus.ready, Routes.matches), isNull);
      expect(go(SessionStatus.ready, Routes.chat('a_b')), isNull);
      expect(go(SessionStatus.ready, Routes.userDetail('u2')), isNull);
      expect(go(SessionStatus.ready, Routes.accountSettings), isNull);
    });
  });
}
