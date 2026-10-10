import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/env.dart';

/// reCAPTCHA Enterprise site key for App Check, passed at build time with
/// `--dart-define=RECAPTCHA_SITE_KEY=...`. It is a public key, not a secret.
const _recaptchaSiteKey = String.fromEnvironment('RECAPTCHA_SITE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: Env.current.firebaseOptions);

  // App Check stays off until a site key is provided, so local runs work
  // before reCAPTCHA Enterprise has been set up.
  if (_recaptchaSiteKey.isNotEmpty) {
    await FirebaseAppCheck.instance.activate(
      providerWeb: ReCaptchaEnterpriseProvider(_recaptchaSiteKey),
    );
  }

  runApp(const ProviderScope(child: PairUpAdminWebApp()));
}
