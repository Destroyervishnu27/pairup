/// Collection and document names used by the repositories.
///
/// Must stay in sync with `firebase/firestore.rules` and the Cloud Functions.
abstract final class FirestorePaths {
  static const users = 'users';
  static const private = 'private';
  static const privateDoc = 'data';
  static const swipes = 'swipes';
  static const matches = 'matches';
  static const messages = 'messages';
  static const reports = 'reports';
  static const blocks = 'blocks';
  static const adminSettings = 'adminSettings';
  static const adminSettingsDoc = 'app';
  static const stats = 'stats';
  static const photoReviews = 'photoReviews';
  static const verifications = 'verifications';
}

/// Region every PairUp Cloud Function runs in.
const functionsRegion = 'asia-south1';
