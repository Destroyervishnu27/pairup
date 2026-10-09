#!/usr/bin/env bash
# Writes placeholder firebase_options_{dev,prod}.dart files where the real ones are missing.
# The real files come from `flutterfire configure` and are never committed, so CI and fresh
# clones need placeholders for the apps to analyze and test. Existing files are left alone.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"

for app in "Pair Up App" "Admin App/Mobile app" "Admin App/Web"; do
  for env in dev prod; do
    file="$root/$app/lib/firebase_options_$env.dart"
    if [ ! -f "$file" ]; then
      cat > "$file" <<'DART'
// Placeholder written by tool/stub_firebase_options.sh.
// Replace it by running `flutterfire configure` (see README).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Firebase is not configured for this environment. Run flutterfire configure.',
  );
}
DART
      echo "stubbed $app/lib/firebase_options_$env.dart"
    fi
  done
done
