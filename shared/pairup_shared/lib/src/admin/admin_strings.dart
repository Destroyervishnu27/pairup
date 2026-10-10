import '../models/moderation.dart';
import '../models/report.dart';
import '../services/auth_repository.dart';

/// User-facing strings of the admin screens shared by admin mobile and web.
abstract final class AdminStrings {
  static const appName = 'PairUp Admin';
  static const adminBadge = 'Admin';
  static const genericError = 'Something went wrong. Please try again.';
  static const tryAgain = 'Try again';
  static const cancel = 'Cancel';
  static const done = 'Done.';
  static const noPermission = 'Your role can view this, but not change it.';

  // Login
  static const loginTitle = 'Sign in to PairUp Admin';
  static const loginSubtitle = 'Use the email and password of your admin account.';
  static const email = 'Email';
  static const password = 'Password';
  static const signIn = 'Sign in';
  static const signOut = 'Sign out';
  static const loginMissing = 'Enter your email and password.';

  static String authError(AuthFailureReason reason) => switch (reason) {
    AuthFailureReason.notAnAdmin => 'This account does not have admin access.',
    AuthFailureReason.wrongCredentials => 'The email or password is not correct.',
    AuthFailureReason.userDisabled => 'This account has been disabled.',
    AuthFailureReason.tooManyRequests => 'Too many attempts. Please wait and try again.',
    AuthFailureReason.network => 'No internet connection.',
    _ => genericError,
  };

  // Navigation
  static const dashboard = 'Dashboard';
  static const home = 'Home';
  static const users = 'Users';
  static const reports = 'Reports';
  static const verifications = 'Verifications';
  static const photoReview = 'Photo review';
  static const more = 'More';

  // Dashboard
  static const last7Days = 'Last 7 days';
  static const totalUsers = 'Total users';
  static const dailyActive = 'Daily active';
  static const newMatches = 'New matches';
  static const openReports = 'Open reports';
  static const recentReports = 'Recent reports';
  static const signupsPerDay = 'Sign-ups per day';
  static const reportedUser = 'Reported user';
  static const reason = 'Reason';
  static const status = 'Status';
  static const review = 'Review';
  static const view = 'View';
  static const noReports = 'No reports yet.';
  static const noStats = 'No activity recorded yet.';
  static const dashboardError = 'The dashboard could not be loaded.';

  // Reports
  static const reportsError = 'Reports could not be loaded.';
  static const reportsEmpty = 'Nothing in this queue';
  static const ban = 'Ban';
  static const warn = 'Warn';
  static const dismiss = 'Dismiss';
  static const startReview = 'Start review';
  static const viewChat = 'View chat';
  static const chatContext = 'Conversation';
  static const chatEmpty = 'No messages in this conversation.';
  static String reportedBy(String name, String ago) => 'Reported by $name · $ago';
  static String handledWith(String action) => 'Closed · $action';
  static String banConfirmTitle(String name) => 'Ban $name?';
  static const banConfirmMessage =
      'Their account is disabled and their profile is hidden. You can unban them later.';

  static String reportStatus(ReportStatus status) => switch (status) {
    ReportStatus.open => 'Open',
    ReportStatus.inReview => 'In review',
    ReportStatus.closed => 'Closed',
  };

  static String reportReason(ReportReason reason) => switch (reason) {
    ReportReason.fakeProfile => 'Fake profile',
    ReportReason.harassment => 'Harassment',
    ReportReason.spam => 'Spam',
    ReportReason.explicitPhoto => 'Explicit photo',
    ReportReason.underage => 'Under 18',
    ReportReason.other => 'Other',
  };

  static String reportAction(ReportAction action) => switch (action) {
    ReportAction.ban => 'Banned',
    ReportAction.warn => 'Warned',
    ReportAction.dismiss => 'Dismissed',
  };

  // Users
  static const searchUsers = 'Search by first name';
  static const usersError = 'Users could not be loaded.';
  static const usersEmpty = 'No users found';
  static const userNotFound = 'This user no longer exists';
  static const banned = 'Banned';
  static const paused = 'Paused';
  static const verified = 'Verified';
  static const active = 'Active';
  static const incomplete = 'Incomplete';
  static const suspend = 'Suspend';
  static const restore = 'Restore';
  static const unban = 'Unban';
  static const resetVerification = 'Reset verification';
  static const deleteUser = 'Delete user';
  static String deleteUserTitle(String name) => 'Delete $name?';
  static const deleteUserMessage =
      'This permanently deletes their account, profile, matches, messages and photos. It cannot be undone.';
  static const delete = 'Delete';
  static const bio = 'Bio';
  static const interests = 'Interests';
  static const photos = 'Photos';
  static const noBio = 'No bio';
  static String userId(String uid) => 'User ID: $uid';

  // Verifications
  static const verificationsError = 'Verification requests could not be loaded.';
  static const verificationsEmpty = 'No verification requests';
  static const approve = 'Approve';
  static const reject = 'Reject';
  static const selfie = 'Selfie';
  static const profilePhoto = 'Profile photo';

  // Photo review
  static const photoReviewError = 'Flagged photos could not be loaded.';
  static const photoReviewEmpty = 'No flagged photos';
  static const remove = 'Remove';
  static String flaggedSignals(PhotoReview review) =>
      'Adult: ${_likelihood(review.adult)} · Violence: ${_likelihood(review.violence)} · Racy: ${_likelihood(review.racy)}';

  static String _likelihood(String value) => value.replaceAll('_', ' ').toLowerCase();

  // Time
  static String ago(DateTime? time, {DateTime? now}) {
    if (time == null) return 'just now';
    final elapsed = (now ?? DateTime.now()).difference(time);
    if (elapsed.inMinutes < 1) return 'just now';
    if (elapsed.inHours < 1) return '${elapsed.inMinutes}m ago';
    if (elapsed.inDays < 1) return '${elapsed.inHours}h ago';
    return '${elapsed.inDays}d ago';
  }
}
