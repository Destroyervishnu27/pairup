import {initializeApp} from "firebase-admin/app";
import {getFirestore} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import {setGlobalOptions} from "firebase-functions/v2";
import {onDocumentCreated} from "firebase-functions/v2/firestore";
import {handleMessageCreated} from "./messages";
import {handleSwipeCreated} from "./swipes";

initializeApp();

// All PairUp functions run in Mumbai, next to Firestore.
setGlobalOptions({region: "asia-south1"});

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
