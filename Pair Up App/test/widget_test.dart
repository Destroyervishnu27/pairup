import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pairup_app/app/session.dart';
import 'package:pairup_app/app/strings.dart';
import 'package:pairup_app/features/auth/application/auth_controller.dart';
import 'package:pairup_app/features/auth/presentation/login_screen.dart';
import 'package:pairup_app/features/auth/presentation/otp_screen.dart';
import 'package:pairup_app/features/auth/presentation/phone_screen.dart';
import 'package:pairup_app/features/auth/presentation/splash_screen.dart';
import 'package:pairup_app/features/discover/presentation/discover_screen.dart';
import 'package:pairup_app/features/onboarding/presentation/onboarding_screen.dart';
import 'package:pairup_shared/pairup_shared.dart';

import 'fakes.dart';

void main() {
  late FakeAuthRepository auth;

  setUp(() => auth = FakeAuthRepository());

  Future<void> openOtpScreen(WidgetTester tester) async {
    await tester.pumpWidget(testApp(auth: auth));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Strings.continueWithPhone));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '9876543210');
    await tester.tap(find.text(Strings.sendCode));
    await tester.pumpAndSettle();
  }

  group('routing by session', () {
    testWidgets('shows the splash screen while loading', (tester) async {
      await tester.pumpWidget(testApp(auth: auth, status: SessionStatus.loading));
      await tester.pumpAndSettle();

      expect(find.byType(SplashScreen), findsOneWidget);
    });

    testWidgets('shows login when signed out, with the PairUp theme', (tester) async {
      await tester.pumpWidget(testApp(auth: auth));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      final theme = Theme.of(tester.element(find.byType(LoginScreen)));
      expect(theme.colorScheme.primary, PairUpColors.primary);
    });

    testWidgets('holds an incomplete profile in onboarding', (tester) async {
      await tester.pumpWidget(testApp(auth: auth, status: SessionStatus.needsOnboarding));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsOneWidget);
    });

    testWidgets('opens Discover with the three tabs when ready', (tester) async {
      await tester.pumpWidget(testApp(auth: auth, status: SessionStatus.ready));
      await tester.pumpAndSettle();

      expect(find.byType(DiscoverScreen), findsOneWidget);
      expect(find.text(Strings.tabMatches), findsOneWidget);
      expect(find.text(Strings.tabProfile), findsOneWidget);
    });
  });

  group('login screen', () {
    testWidgets('offers Phone and Google, and hides Apple on Android', (tester) async {
      await tester.pumpWidget(testApp(auth: auth));
      await tester.pumpAndSettle();

      expect(find.text(Strings.continueWithPhone), findsOneWidget);
      expect(find.text(Strings.continueWithGoogle), findsOneWidget);
      expect(find.text(Strings.continueWithApple), findsNothing);
      expect(find.textContaining('18+ only', findRichText: true), findsOneWidget);
    });

    testWidgets('offers Apple on iOS', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await tester.pumpWidget(testApp(auth: auth));
      await tester.pumpAndSettle();

      expect(find.text(Strings.continueWithApple), findsOneWidget);
      await tester.tap(find.text(Strings.continueWithApple));
      await tester.pumpAndSettle();
      expect(auth.appleSignIns, 1);

      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('signs in with Google', (tester) async {
      await tester.pumpWidget(testApp(auth: auth));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.continueWithGoogle));
      await tester.pumpAndSettle();

      expect(auth.googleSignIns, 1);
    });

    testWidgets('shows an error when Google sign-in fails', (tester) async {
      auth.nextFailure = AuthFailureReason.network;
      await tester.pumpWidget(testApp(auth: auth));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.continueWithGoogle));
      await tester.pumpAndSettle();

      expect(find.text(Strings.errorNetwork), findsOneWidget);
    });

    testWidgets('stays quiet when the user cancels Google sign-in', (tester) async {
      auth.nextFailure = AuthFailureReason.cancelled;
      await tester.pumpWidget(testApp(auth: auth));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.continueWithGoogle));
      await tester.pumpAndSettle();

      expect(find.text(Strings.genericError), findsNothing);
    });
  });

  group('phone sign-in', () {
    testWidgets('rejects an invalid number without sending a code', (tester) async {
      await tester.pumpWidget(testApp(auth: auth));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.continueWithPhone));
      await tester.pumpAndSettle();
      expect(find.byType(PhoneScreen), findsOneWidget);

      await tester.enterText(find.byType(TextField), '12345');
      await tester.tap(find.text(Strings.sendCode));
      await tester.pumpAndSettle();

      expect(find.text(Strings.phoneInvalid), findsOneWidget);
      expect(auth.sentTo, isEmpty);
    });

    testWidgets('sends the code to the +91 number and opens the OTP screen', (tester) async {
      await openOtpScreen(tester);

      expect(auth.sentTo, ['+919876543210']);
      expect(find.byType(OtpScreen), findsOneWidget);
      expect(find.text(Strings.otpSubtitle('+919876543210')), findsOneWidget);
    });

    testWidgets('shows the failure when the code cannot be sent', (tester) async {
      auth.nextFailure = AuthFailureReason.tooManyRequests;
      await openOtpScreen(tester);

      expect(find.byType(OtpScreen), findsNothing);
      expect(find.text(Strings.errorTooManyRequests), findsOneWidget);
    });

    testWidgets('verifies automatically once six digits are entered', (tester) async {
      await openOtpScreen(tester);
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pumpAndSettle();

      expect(auth.confirmedCodes, ['123456']);
    });

    testWidgets('shows an error and clears the boxes for a wrong code', (tester) async {
      await openOtpScreen(tester);
      auth.nextFailure = AuthFailureReason.invalidCode;
      await tester.enterText(find.byType(TextField), '000000');
      await tester.pumpAndSettle();

      expect(find.text(Strings.errorInvalidCode), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty);
    });

    testWidgets('allows a resend only after 30 seconds, reusing the resend token', (tester) async {
      await openOtpScreen(tester);
      expect(find.text(Strings.resendIn(30)), findsOneWidget);

      await tester.tap(find.text(Strings.resendIn(30)));
      await tester.pump();
      expect(auth.sentTo, hasLength(1));

      await tester.pump(const Duration(seconds: 31));
      await tester.tap(find.text(Strings.resendCode));
      await tester.pump();
      await tester.pump();

      expect(auth.sentTo, ['+919876543210', '+919876543210']);
      expect(auth.resendTokens, [null, 7]);
      expect(find.text(Strings.resendIn(30)), findsOneWidget);

      // Let the snackbar and the new timer finish.
      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();
    });
  });

  group('AuthController.normalizePhone', () {
    test('builds an E.164 number from ten digits', () {
      expect(AuthController.normalizePhone('+91', '98765 43210'), '+919876543210');
    });

    test('rejects short numbers and ones that cannot be Indian mobiles', () {
      expect(AuthController.normalizePhone('+91', '98765'), isNull);
      expect(AuthController.normalizePhone('+91', '1234567890'), isNull);
      expect(AuthController.normalizePhone('+91', ''), isNull);
    });
  });
}
