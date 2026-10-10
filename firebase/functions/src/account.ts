import type {Auth} from "firebase-admin/auth";
import type {Firestore} from "firebase-admin/firestore";
import {HttpsError} from "firebase-functions/v2/https";
import {type Caller, isAdminRole, requireAuth, requireString} from "./admin";
import {BLOCKS, MATCHES, USERS} from "./paths";

/** Deletes every file under a folder; implemented by Cloud Storage in production. */
export type DeleteFolder = (prefix: string) => Promise<void>;

/**
 * Deletes everything PairUp stores about a user (required by both app stores
 * and the DPDP Act): the profile with its private data and swipes, every
 * match and its messages, blocks in both directions, photos, and finally the
 * Auth account.
 *
 * Reports about the user are kept so moderation history survives; they only
 * hold uids.
 */
export async function deleteUserData(
  db: Firestore,
  auth: Auth,
  deleteFolder: DeleteFolder,
  uid: string,
): Promise<void> {
  const [matches, blocksBy, blocksOf] = await Promise.all([
    db.collection(MATCHES).where("users", "array-contains", uid).get(),
    db.collection(BLOCKS).where("blockerId", "==", uid).get(),
    db.collection(BLOCKS).where("blockedId", "==", uid).get(),
  ]);

  // recursiveDelete removes subcollections too (messages, private, swipes).
  await Promise.all([
    ...matches.docs.map((match) => db.recursiveDelete(match.ref)),
    ...blocksBy.docs.map((block) => block.ref.delete()),
    ...blocksOf.docs.map((block) => block.ref.delete()),
    db.recursiveDelete(db.doc(`${USERS}/${uid}`)),
    deleteFolder(`users/${uid}/`),
  ]);

  try {
    await auth.deleteUser(uid);
  } catch (error) {
    // Already gone is fine; anything else should surface.
    if ((error as {code?: string}).code !== "auth/user-not-found") throw error;
  }
}

/**
 * Callable entry point. A user deletes their own account by calling it with
 * no uid; a moderator may pass the uid of another user.
 */
export async function deleteAccount(
  db: Firestore,
  auth: Auth,
  deleteFolder: DeleteFolder,
  caller: Caller | undefined,
  data: {uid?: unknown},
): Promise<{uid: string}> {
  const signedIn = requireAuth(caller);
  const target = data.uid === undefined || data.uid === null
    ? signedIn.uid
    : requireString(data.uid, "uid");

  if (target !== signedIn.uid) {
    const canModerate = isAdminRole(signedIn.role) && signedIn.role !== "viewer";
    if (!canModerate) {
      throw new HttpsError("permission-denied", "You can only delete your own account.");
    }
  }

  await deleteUserData(db, auth, deleteFolder, target);
  return {uid: target};
}
