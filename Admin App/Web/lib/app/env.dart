import 'package:firebase_core/firebase_core.dart';

import '../firebase_options_dev.dart' as dev_options;
import '../firebase_options_prod.dart' as prod_options;

/// Build environment, chosen with `--dart-define=ENV=dev|prod` (defaults to dev).
enum Env {
  dev,
  prod;

  static const _name = String.fromEnvironment('ENV', defaultValue: 'dev');

  static Env get current => _name == 'prod' ? Env.prod : Env.dev;

  /// Firebase options of the project that belongs to this environment.
  FirebaseOptions get firebaseOptions => switch (this) {
    Env.dev => dev_options.DefaultFirebaseOptions.currentPlatform,
    Env.prod => prod_options.DefaultFirebaseOptions.currentPlatform,
  };
}
