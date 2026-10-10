/// Facts about this build of the app.
abstract final class AppInfo {
  /// The app version, compared with `adminSettings.minAppVersion`.
  ///
  /// Must match `version:` in pubspec.yaml (without the `+build` part); a test
  /// fails if the two drift apart.
  static const version = '1.0.0';
}
