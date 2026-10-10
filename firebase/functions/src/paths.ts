// Collection names and ids shared by the Functions.
// Must stay in sync with FirestorePaths and matchIdFor in shared/pairup_shared.

export const USERS = "users";
export const PRIVATE_DOC = "private/data";
export const SWIPES = "swipes";
export const MATCHES = "matches";
export const MESSAGES = "messages";
export const REPORTS = "reports";
export const BLOCKS = "blocks";
export const ADMIN_SETTINGS_DOC = "adminSettings/app";
export const STATS = "stats";
export const PHOTO_REVIEWS = "photoReviews";

/** Likes a free user may send per 24 hours when no admin setting exists. */
export const DEFAULT_DAILY_LIKE_LIMIT = 50;

/** The like counter starts again this long after `likesResetAt`. */
export const LIKE_WINDOW_MS = 24 * 60 * 60 * 1000;

/** Document id of the match between two users: both uids sorted, joined with `_`. */
export function matchIdFor(uidA: string, uidB: string): string {
  return uidA <= uidB ? `${uidA}_${uidB}` : `${uidB}_${uidA}`;
}

/** Document id of a block: `blockerUid_blockedUid`. */
export function blockIdFor(blockerId: string, blockedId: string): string {
  return `${blockerId}_${blockedId}`;
}

export function privateRef(db: FirebaseFirestore.Firestore, uid: string) {
  return db.doc(`${USERS}/${uid}/${PRIVATE_DOC}`);
}
