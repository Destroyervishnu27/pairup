import {FieldValue} from "firebase-admin/firestore";
import type {Firestore} from "firebase-admin/firestore";
import type {Messaging} from "firebase-admin/messaging";
import {privateRef} from "./paths";

export interface PushContent {
  title: string;
  body: string;
  /** Tells the app what to open when the notification is tapped. */
  data?: Record<string, string>;
}

/** FCM error codes that mean a token will never work again. */
const DEAD_TOKEN_CODES = new Set([
  "messaging/registration-token-not-registered",
  "messaging/invalid-registration-token",
  "messaging/invalid-argument",
]);

/**
 * Sends a notification to every device of `uid` and forgets tokens FCM reports
 * as unregistered. Never throws: a failed push must not fail the trigger.
 */
export async function sendPushToUser(
  db: Firestore,
  messaging: Messaging,
  uid: string,
  content: PushContent,
): Promise<void> {
  try {
    const ref = privateRef(db, uid);
    const privateDoc = await ref.get();
    // The user switched notifications off in the app's settings.
    if (privateDoc.get("notificationsMuted") === true) return;
    const tokens: string[] = privateDoc.get("fcmTokens") ?? [];
    if (tokens.length === 0) return;

    const response = await messaging.sendEachForMulticast({
      tokens,
      notification: {title: content.title, body: content.body},
      data: content.data,
      android: {priority: "high"},
      apns: {payload: {aps: {sound: "default"}}},
    });

    const dead = tokens.filter((_, i) => {
      const code = response.responses[i]?.error?.code;
      return code !== undefined && DEAD_TOKEN_CODES.has(code);
    });
    if (dead.length > 0) {
      await ref.update({fcmTokens: FieldValue.arrayRemove(...dead)});
    }
  } catch (error) {
    // Log the failure without the tokens or any user data.
    console.error("Push failed", error instanceof Error ? error.message : "unknown error");
  }
}
