import {initializeApp} from "firebase-admin/app";
import {getAuth} from "firebase-admin/auth";
import {getFirestore} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import {getStorage} from "firebase-admin/storage";
import {setGlobalOptions} from "firebase-functions/v2";
import {onDocumentCreated, onDocumentUpdated} from "firebase-functions/v2/firestore";
import {type CallableRequest, onCall} from "firebase-functions/v2/https";
import {onSchedule} from "firebase-functions/v2/scheduler";
import {onObjectFinalized} from "firebase-functions/v2/storage";
import * as account from "./account";
import * as admin from "./admin";
import {broadcastPush as sendBroadcast} from "./broadcast";
import {handleMessageCreated, handleMessageUpdated} from "./messages";
import {type Likelihood, type SafeSearch, handlePhotoUploaded} from "./photos";
import {aggregateDailyStats as runDailyStats} from "./stats";
import {handleSwipeCreated} from "./swipes";

initializeApp();

// All PairUp functions run in Mumbai, next to Firestore.
setGlobalOptions({region: "asia-south1"});

/** The signed-in caller of a callable Function and their admin role, if any. */
function callerOf(request: CallableRequest): admin.Caller | undefined {
  return request.auth ? {uid: request.auth.uid, role: request.auth.token.role} : undefined;
}

// ---------- Firestore triggers ----------

/**
 * A swipe was written. Enforces the daily like limit, and creates the match
 * (the only place matches are created) when the like is mutual.
 */
export const onSwipeCreated = onDocumentCreated(
  "users/{uid}/swipes/{targetUid}",
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;
    await handleSwipeCreated(getFirestore(), getMessaging(), {
      uid: event.params.uid,
      targetUid: event.params.targetUid,
      direction: snapshot.get("direction"),
      swipeRef: snapshot.ref,
    });
  },
);

/** A chat message was sent. Updates the match summary and pushes the receiver. */
export const onMessageCreated = onDocumentCreated(
  "matches/{matchId}/messages/{messageId}",
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) return;
    await handleMessageCreated(getFirestore(), getMessaging(), {
      matchId: event.params.matchId,
      senderId: snapshot.get("senderId"),
      text: snapshot.get("text"),
    });
  },
);

/** A message changed. Keeps the match preview from showing a message deleted for everyone. */
export const onMessageUpdated = onDocumentUpdated(
  "matches/{matchId}/messages/{messageId}",
  async (event) => {
    if (!event.data) return;
    await handleMessageUpdated(getFirestore(), {
      matchId: event.params.matchId,
      messageId: event.params.messageId,
      wasDeletedForEveryone: event.data.before.get("deletedForEveryone"),
      isDeletedForEveryone: event.data.after.get("deletedForEveryone"),
    });
  },
);

// ---------- Storage trigger ----------

/** Cloud Vision SafeSearch on a file in Cloud Storage. */
const visionSafeSearch: SafeSearch = async (gcsUri) => {
  // Loaded on first use: the Vision client is heavy and only this trigger needs it.
  const {ImageAnnotatorClient} = await import("@google-cloud/vision");
  const [result] = await new ImageAnnotatorClient().safeSearchDetection(gcsUri);
  const annotation = result.safeSearchAnnotation;
  if (!annotation) return null;
  return {
    adult: (annotation.adult ?? "UNKNOWN") as Likelihood,
    violence: (annotation.violence ?? "UNKNOWN") as Likelihood,
    racy: (annotation.racy ?? "UNKNOWN") as Likelihood,
  };
};

/** A profile photo was uploaded. Explicit photos are hidden and queued for review. */
export const onPhotoUploaded = onObjectFinalized(async (event) => {
  await handlePhotoUploaded(getFirestore(), visionSafeSearch, {
    bucket: event.data.bucket,
    name: event.data.name,
    contentType: event.data.contentType,
  });
});

// ---------- Scheduled ----------

/** Writes `stats/daily_YYYY-MM-DD` for the admin dashboard, every hour. */
export const aggregateDailyStats = onSchedule(
  {schedule: "5 * * * *", timeZone: "Asia/Kolkata"},
  async () => {
    await runDailyStats(getFirestore());
  },
);

// ---------- Callable ----------

/** SuperAdmin: give an account an admin role, or remove it. */
export const setAdminRole = onCall((request) =>
  admin.setAdminRole(getAuth(), callerOf(request), request.data ?? {}),
);

/** SuperAdmin: list the accounts that have an admin role. */
export const listAdmins = onCall((request) => admin.listAdmins(getAuth(), callerOf(request)));

/** Moderator: ban or unban a user. */
export const banUser = onCall((request) =>
  admin.banUser(getFirestore(), getAuth(), callerOf(request), request.data ?? {}),
);

/** A user deletes their own account; a moderator may delete someone else's. */
export const deleteAccount = onCall((request) =>
  account.deleteAccount(
    getFirestore(),
    getAuth(),
    (prefix) => getStorage().bucket().deleteFiles({prefix}),
    callerOf(request),
    request.data ?? {},
  ),
);

/** SuperAdmin: send a push to all users or a segment. */
export const broadcastPush = onCall((request) =>
  sendBroadcast(getFirestore(), getMessaging(), callerOf(request), request.data ?? {}),
);
