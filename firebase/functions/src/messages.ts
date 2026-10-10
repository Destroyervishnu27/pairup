import {FieldValue} from "firebase-admin/firestore";
import type {Firestore} from "firebase-admin/firestore";
import type {Messaging} from "firebase-admin/messaging";
import {BLOCKS, MATCHES, USERS, blockIdFor} from "./paths";
import {sendPushToUser} from "./push";

export type MessageOutcome =
  | "ignored" // malformed message, missing match or sender not in the match
  | "inactive" // the match was ended; nothing is updated
  | "updated" // match updated, push skipped (blocked)
  | "notified"; // match updated and push sent

export interface MessageEvent {
  matchId: string;
  senderId: unknown;
  text: unknown;
}

/** Longest message preview stored on the match and sent in the push. */
const PREVIEW_LENGTH = 50;

function preview(text: string): string {
  return text.length > PREVIEW_LENGTH ? `${text.slice(0, PREVIEW_LENGTH)}…` : text;
}

/**
 * Handles a new chat message: updates the match's last message and the
 * receiver's unread count, then pushes the receiver unless they are blocked.
 */
export async function handleMessageCreated(
  db: Firestore,
  messaging: Messaging,
  event: MessageEvent,
): Promise<MessageOutcome> {
  const {matchId, senderId, text} = event;
  if (typeof senderId !== "string" || typeof text !== "string") return "ignored";

  const matchRef = db.doc(`${MATCHES}/${matchId}`);
  const match = await matchRef.get();
  const users: string[] = match.get("users") ?? [];
  if (!match.exists || !users.includes(senderId)) return "ignored";
  if (match.get("isActive") !== true) return "inactive";

  const receiverId = users.find((uid) => uid !== senderId);
  if (receiverId === undefined) return "ignored";

  await matchRef.update({
    lastMessage: preview(text),
    lastMessageAt: FieldValue.serverTimestamp(),
    [`unread.${receiverId}`]: FieldValue.increment(1),
    // The sender has stopped typing.
    [`typing.${senderId}`]: FieldValue.delete(),
  });

  const [senderBlocked, receiverBlocked, sender] = await db.getAll(
    db.doc(`${BLOCKS}/${blockIdFor(receiverId, senderId)}`),
    db.doc(`${BLOCKS}/${blockIdFor(senderId, receiverId)}`),
    db.doc(`${USERS}/${senderId}`),
  );
  if (senderBlocked.exists || receiverBlocked.exists) return "updated";

  await sendPushToUser(db, messaging, receiverId, {
    title: sender.get("name") ?? "PairUp",
    body: preview(text),
    data: {type: "message", matchId},
  });
  return "notified";
}
