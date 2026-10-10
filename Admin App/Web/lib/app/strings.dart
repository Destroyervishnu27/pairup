/// User-facing strings for the web-only parts of the PairUp Admin panel.
/// Strings of the screens shared with admin mobile live in `AdminStrings`.
abstract final class Strings {
  static const appName = 'PairUp Admin';

  // Navigation
  static const matches = 'Matches';
  static const notifications = 'Notifications';
  static const settings = 'Settings';
  static const adminUsers = 'Admin users';
  static const openMenu = 'Open menu';
  static String signedInAs(String role) => 'Signed in as $role';
  static const roleSuperAdmin = 'Super admin';
  static const roleModerator = 'Moderator';
  static const roleViewer = 'Viewer';

  // Matches
  static const matchesSubtitle = 'Look up a match by user ID or match ID.';
  static const matchLookupHint = 'User ID or match ID';
  static const search = 'Search';
  static const matchesNone = 'No matches found';
  static const matchesPrompt = 'Enter a user ID to see their matches';
  static const matchActive = 'Active';
  static const matchEnded = 'Ended';
  static const deactivate = 'Deactivate';
  static const noMessagesYet = 'No messages yet';
  static String deactivateTitle(String a, String b) => 'Deactivate the match between $a and $b?';
  static const deactivateMessage = 'Their conversation disappears for both of them.';

  // Notifications
  static const notificationsSubtitle = 'Send a push to all active users or to a segment.';
  static const pushTitle = 'Title';
  static const pushBody = 'Message';
  static const segment = 'Segment (leave empty to reach everyone)';
  static const city = 'City';
  static const gender = 'Gender';
  static const anyGender = 'Any';
  static const man = 'Men';
  static const woman = 'Women';
  static const other = 'Non-binary';
  static const minAge = 'Minimum age';
  static const maxAge = 'Maximum age';
  static const sendPush = 'Send notification';
  static const pushMissing = 'Enter a title and a message.';
  static const pushAgeInvalid = 'Ages must be whole numbers of 18 or more, with minimum ≤ maximum.';
  static const pushConfirmTitle = 'Send this notification?';
  static const pushConfirmEveryone = 'It goes to every active user.';
  static const pushConfirmSegment = 'It goes to every active user in the chosen segment.';
  static const send = 'Send';
  static String pushResult(int users, int delivered, int failed) =>
      'Matched $users users · delivered to $delivered devices · $failed failed';
  static const pushError = 'The notification could not be sent.';

  // Settings
  static const settingsSubtitle = 'These apply to every user of the app.';
  static const dailyLikeLimit = 'Daily like limit';
  static const dailyLikeLimitHint = 'Likes a free user may send per 24 hours';
  static const minAgeSetting = 'Minimum age';
  static const minAgeHint = 'Never below 18';
  static const minAppVersion = 'Minimum app version';
  static const minAppVersionHint = 'For example 1.0.0. Leave empty for no gate.';
  static const bannedWords = 'Banned words';
  static const bannedWordsHint = 'One word or phrase per line';
  static const saveSettings = 'Save settings';
  static const settingsSaved = 'Settings saved.';
  static const settingsInvalid =
      'Check the values: the like limit must be 0 or more, the minimum age 18 or more, and the version like 1.0.0.';
  static const settingsError = 'Settings could not be loaded.';

  // Admin users
  static const adminUsersSubtitle = 'People who can sign in to this panel.';
  static const addAdmin = 'Add or change an admin';
  static const adminEmail = 'Email of an existing account';
  static const role = 'Role';
  static const assignRole = 'Assign role';
  static const removeAccess = 'Remove access';
  static const adminsError = 'Admin accounts could not be loaded.';
  static const adminsEmpty = 'No admin accounts yet';
  static const adminEmailMissing = 'Enter the email of the account.';
  static const roleChangeError =
      'The role could not be changed. Check that an account with that email exists.';
  static const roleChanged = 'Role updated. It applies the next time they sign in.';
  static String removeAccessTitle(String email) => 'Remove admin access for $email?';
  static const removeAccessMessage = 'They will no longer be able to sign in to this panel.';
  static const disabledAccount = 'Disabled';

}
