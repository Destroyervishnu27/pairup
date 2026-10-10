import {FieldValue, Timestamp} from "firebase-admin/firestore";
import type {DocumentReference, Firestore} from "firebase-admin/firestore";
import type {Messaging} from "firebase-admin/messaging";
import {
  ADMIN_SETTINGS_DOC,
  BLOCKS,
  DEFAULT_DAILY_LIKE_LIMIT,
  LIKE_WINDOW_MS,
  MATCHES,
  SWIPES,
  USERS,
  blockIdFor,
  matchIdFor,
  privateRef,
} from "./paths";
import {sendPushToUser} from "./push";

export type SwipeDirection = "like" | "pass" | "superlike";

export type SwipeOutcome =
  | "ignored" // a pass, or a malformed swipe
  | "overLimit" // refused: daily like limit reached
  | "blocked" // one user has blocked the other
  | "liked" // counted, no match yet
  | "matched"; // counted and a new match was created

export interface SwipeEvent {
  uid: string;
  targetUid: string;
  direction: unknown;
  swipeRef: DocumentReference;
}

/**
 * Counts a like against the daily limit. Returns false when the limit is
 * reached. Safe to run twice for the same swipe: a counted swipe is marked.
 */
async function countLike(db: Firestore, event: SwipeEvent, now: Date): Promise<boolean> {
  return db.runTransaction(async (tx) => {
    const [swipe, settings, privateDoc] = await Promise.all([
      tx.get(event.swipeRef),
      tx.get(db.doc(ADMIN_SETTINGS_DOC)),
      tx.get(privateRef(db, event.uid)),
    ]);
    if (!swipe.exists) return false;
    if (swipe.get("counted") === true) return true;

    const limit: number = settings.get("dailyLikeLimit") ?? DEFAULT_DAILY_LIKE_LIMIT;
    const resetAt: Timestamp | undefined = privateDoc.get("likesResetAt");
    const windowOpen = resetAt !== undefined && now.getTime() - resetAt.toMillis() < LIKE_WINDOW_MS;
    const used: number = windowOpen ? (privateDoc.get("likesToday") ?? 0) : 0;

    if (used >= limit) return false;

    tx.set(
      privateRef(db, event.uid),
      {likesToday: used + 1, likesResetAt: windowOpen ? resetAt : Timestamp.fromDate(now)},
      {merge: true},
    );
    tx.update(event.swipeRef, {counted: true});
    return true;
  });
}

async function isBlockedEitherWay(db: Firestore, a: string, b: string): Promise<boolean> {
  const [ab, ba] = await db.getAll(
    db.doc(`${BLOCKS}/${blockIdFor(a, b)}`),
    db.doc(`${BLOCKS}/${blockIdFor(b, a)}`),
  );
  return ab.exists || ba.exists;
}

/**
 * Creates the match unless it already exists. Returns true only for the call
 * that created it, so two simultaneous likes produce one match and one push.
 */
async function createMatch(db: Firestore, uid: string, targetUid: string): Promise<boolean> {
  const ref = db.doc(`${MATCHES}/${matchIdFor(uid, targetUid)}`);
  return db.runTransaction(async (tx) => {
    if ((await tx.get(ref)).exists) return false;
    tx.create(ref, {
      users: [uid, targetUid].sort(),
      createdAt: FieldValue.serverTimestamp(),
      lastMessage: null,
      // Lets new matches sort with conversations in the match list.
      lastMessageAt: FieldValue.serverTimestamp(),
      unread: {[uid]: 0, [targetUid]: 0},
      isActive: true,
      typing: {},
    });
    return true;
  });
}

/**
 * Handles a new swipe: enforces the daily like limit, pushes a super like, and
 * creates the match when the other person has already liked back.
 */
export async function handleSwipeCreated(
  db: Firestore,
  messaging: Messaging,
  event: SwipeEvent,
  now: Date = new Date(),
): Promise<SwipeOutcome> {
  const {uid, targetUid, direction} = event;
  if (direction !== "like" && direction !== "superlike") return "ignored";
  if (uid === targetUid) return "ignored";

  if (!(await countLike(db, event, now))) {
    // Over the limit: the like does not stand, so it can be sent again tomorrow.
    await event.swipeRef.delete();
    return "overLimit";
  }

  if (await isBlockedEitherWay(db, uid, targetUid)) return "blocked";

  const reverse = await db.doc(`${USERS}/${targetUid}/${SWIPES}/${uid}`).get();
  const likedBack = reverse.exists && ["like", "superlike"].includes(reverse.get("direction"));

  if (likedBack && (await createMatch(db, uid, targetUid))) {
    const matchId = matchIdFor(uid, targetUid);
    const push = {
      title: "PairUp",
      body: "You have a new match!",
      data: {type: "match", matchId},
    };
    await Promise.all([
      sendPushToUser(db, messaging, uid, push),
      sendPushToUser(db, messaging, targetUid, push),
    ]);
    return "matched";
  }

  if (direction === "superlike" && !likedBack) {
    await sendPushToUser(db, messaging, targetUid, {
      title: "PairUp",
      body: "Someone super liked you",
      data: {type: "superlike"},
    });
  }
  return "liked";
}
