/// User-facing strings for the mobile-only parts of the PairUp Admin app.
/// Strings of the screens shared with admin web live in `AdminStrings`.
abstract final class Strings {
  static const appName = 'PairUp Admin';

  // More tab
  static const account = 'Account';
  static const moderation = 'Moderation';
  static String signedInAs(String role) => 'Signed in as $role';
  static const roleSuperAdmin = 'Super admin';
  static const roleModerator = 'Moderator';
  static const roleViewer = 'Viewer';
  static const webOnlyNote =
      'Matches, notifications, settings and admin users are managed in the web panel.';
}
