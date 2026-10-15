// Tests for the swipe and message triggers, run against the Firestore emulator:
//   firebase emulators:exec --only firestore --project demo-pairup "npm --prefix firebase/functions test"
import assert from "node:assert/strict";
import {beforeEach, describe, test} from "node:test";
import {initializeApp} from "firebase-admin/app";
import {Timestamp, getFirestore} from "firebase-admin/firestore";
import {DELETED_MESSAGE_PREVIEW, handleMessageCreated, handleMessageUpdated} from "../lib/messages.js";
import {handleSwipeCreated} from "../lib/swipes.js";

assert.ok(process.env.FIRESTORE_EMULATOR_HOST, "Run these tests through the Firestore emulator");

initializeApp({projectId: "demo-pairup"});
const db = getFirestore();

/** Stands in for FCM: records what was sent and can report dead tokens. */
function fakeMessaging({deadTokens = []} = {}) {
  const sent = [];
  return {
    sent,
    async sendEachForMulticast(message) {
      sent.push(message);
      return {
        responses: message.tokens.map((token) =>
          deadTokens.includes(token)
            ? {success: false, error: {code: "messaging/registration-token-not-registered"}}
            : {success: true},
        ),
      };
    },
  };
}

async function clearFirestore() {
  const host = process.env.FIRESTORE_EMULATOR_HOST;
  await fetch(`http://${host}/emulator/v1/projects/demo-pairup/databases/(default)/documents`, {
    method: "DELETE",
  });
}

/** Writes a swipe and runs the trigger on it, as Firestore would. */
async function swipe(messaging, uid, targetUid, direction, now) {
  const swipeRef = db.doc(`users/${uid}/swipes/${targetUid}`);
  await swipeRef.set({direction, createdAt: Timestamp.now()});
  return handleSwipeCreated(db, messaging, {uid, targetUid, direction, swipeRef}, now);
}

async function giveToken(uid, ...tokens) {
  await db.doc(`users/${uid}/private/data`).set({fcmTokens: tokens}, {merge: true});
}

beforeEach(clearFirestore);

describe("onSwipeCreated", () => {
  test("a pass does nothing", async () => {
    const messaging = fakeMessaging();
    assert.equal(await swipe(messaging, "a", "b", "pass"), "ignored");
    assert.equal((await db.doc("users/a/private/data").get()).exists, false);
  });

  test("a one-sided like is counted but makes no match", async () => {
    const messaging = fakeMessaging();
    assert.equal(await swipe(messaging, "a", "b", "like"), "liked");

    assert.equal((await db.doc("users/a/private/data").get()).get("likesToday"), 1);
    assert.equal((await db.doc("matches/a_b").get()).exists, false);
    assert.equal(messaging.sent.length, 0);
  });

  test("a mutual like creates one match and pushes both users", async () => {
    const messaging = fakeMessaging();
    await giveToken("a", "token-a");
    await giveToken("b", "token-b");

    await swipe(messaging, "b", "a", "like");
    assert.equal(await swipe(messaging, "a", "b", "like"), "matched");

    const match = await db.doc("matches/a_b").get();
    assert.deepEqual(match.get("users"), ["a", "b"]);
    assert.equal(match.get("isActive"), true);
    assert.equal(match.get("lastMessage"), null);
    assert.deepEqual(match.get("unread"), {a: 0, b: 0});
    assert.ok(match.get("lastMessageAt") instanceof Timestamp);

    assert.equal(messaging.sent.length, 2);
    assert.deepEqual(messaging.sent.map((m) => m.tokens[0]).sort(), ["token-a", "token-b"]);
    assert.equal(messaging.sent[0].notification.body, "You have a new match!");
    assert.deepEqual(messaging.sent[0].data, {type: "match", matchId: "a_b"});
  });

  test("the match id is the same whoever likes second", async () => {
    const messaging = fakeMessaging();
    await swipe(messaging, "zed", "amy", "like");
    await swipe(messaging, "amy", "zed", "like");
    assert.equal((await db.doc("matches/amy_zed").get()).exists, true);
  });

  test("simultaneous likes create exactly one match and one pair of pushes", async () => {
    const messaging = fakeMessaging();
    await giveToken("a", "token-a");
    await giveToken("b", "token-b");
    await db.doc("users/a/swipes/b").set({direction: "like"});
    await db.doc("users/b/swipes/a").set({direction: "like"});

    const outcomes = await Promise.all([
      handleSwipeCreated(db, messaging, {
        uid: "a",
        targetUid: "b",
        direction: "like",
        swipeRef: db.doc("users/a/swipes/b"),
      }),
      handleSwipeCreated(db, messaging, {
        uid: "b",
        targetUid: "a",
        direction: "like",
        swipeRef: db.doc("users/b/swipes/a"),
      }),
    ]);

    assert.deepEqual([...outcomes].sort(), ["liked", "matched"]);
    assert.equal((await db.collection("matches").get()).size, 1);
    assert.equal(messaging.sent.length, 2);
  });

  test("running the trigger twice for one swipe counts it once", async () => {
    const messaging = fakeMessaging();
    await swipe(messaging, "b", "a", "like");
    const swipeRef = db.doc("users/a/swipes/b");
    await swipeRef.set({direction: "like"});
    const event = {uid: "a", targetUid: "b", direction: "like", swipeRef};

    assert.equal(await handleSwipeCreated(db, messaging, event), "matched");
    assert.equal(await handleSwipeCreated(db, messaging, event), "liked");

    assert.equal((await db.doc("users/a/private/data").get()).get("likesToday"), 1);
    assert.equal((await db.collection("matches").get()).size, 1);
  });

  test("a super like pushes the target when there is no match yet", async () => {
    const messaging = fakeMessaging();
    await giveToken("b", "token-b");

    assert.equal(await swipe(messaging, "a", "b", "superlike"), "liked");

    assert.equal(messaging.sent.length, 1);
    assert.deepEqual(messaging.sent[0].tokens, ["token-b"]);
    assert.equal(messaging.sent[0].notification.body, "Someone super liked you");
  });

  test("the daily limit refuses the like and removes the swipe", async () => {
    const messaging = fakeMessaging();
    await db.doc("adminSettings/app").set({dailyLikeLimit: 2});

    assert.equal(await swipe(messaging, "a", "b", "like"), "liked");
    assert.equal(await swipe(messaging, "a", "c", "superlike"), "liked");
    assert.equal(await swipe(messaging, "a", "d", "like"), "overLimit");

    assert.equal((await db.doc("users/a/swipes/d").get()).exists, false);
    assert.equal((await db.doc("users/a/private/data").get()).get("likesToday"), 2);
  });

  test("the limit defaults to 50 and passes never count", async () => {
    const messaging = fakeMessaging();
    await db.doc("users/a/private/data").set({likesToday: 50, likesResetAt: Timestamp.now()});

    assert.equal(await swipe(messaging, "a", "b", "like"), "overLimit");
    assert.equal(await swipe(messaging, "a", "c", "pass"), "ignored");
    assert.equal((await db.doc("users/a/swipes/c").get()).exists, true);
  });

  test("the counter starts again after 24 hours", async () => {
    const messaging = fakeMessaging();
    const yesterday = new Date(Date.now() - 25 * 60 * 60 * 1000);
    await db.doc("users/a/private/data").set({
      likesToday: 50,
      likesResetAt: Timestamp.fromDate(yesterday),
    });
    const now = new Date();

    assert.equal(await swipe(messaging, "a", "b", "like", now), "liked");

    const privateDoc = await db.doc("users/a/private/data").get();
    assert.equal(privateDoc.get("likesToday"), 1);
    assert.equal(privateDoc.get("likesResetAt").toMillis(), now.getTime());
  });

  test("the over-limit like of one user still lets the other match later", async () => {
    const messaging = fakeMessaging();
    await db.doc("adminSettings/app").set({dailyLikeLimit: 0});
    await db.doc("users/b/swipes/a").set({direction: "like"});

    assert.equal(await swipe(messaging, "a", "b", "like"), "overLimit");
    assert.equal((await db.doc("matches/a_b").get()).exists, false);
  });

  test("blocked users never match", async () => {
    const messaging = fakeMessaging();
    await db.doc("blocks/b_a").set({blockerId: "b", blockedId: "a"});
    await db.doc("users/b/swipes/a").set({direction: "like"});

    assert.equal(await swipe(messaging, "a", "b", "like"), "blocked");
    assert.equal((await db.doc("matches/a_b").get()).exists, false);
  });

  test("tokens FCM reports as unregistered are forgotten", async () => {
    const messaging = fakeMessaging({deadTokens: ["old-token"]});
    await giveToken("b", "old-token", "good-token");

    await swipe(messaging, "a", "b", "superlike");

    assert.deepEqual((await db.doc("users/b/private/data").get()).get("fcmTokens"), ["good-token"]);
  });
});

describe("onMessageCreated", () => {
  async function seedMatch(overrides = {}) {
    await db.doc("users/a").set({name: "Aanya"});
    await db.doc("matches/a_b").set({
      users: ["a", "b"],
      isActive: true,
      lastMessage: null,
      unread: {a: 0, b: 0},
      typing: {a: Timestamp.now()},
      ...overrides,
    });
  }

  test("updates the match and pushes the receiver with the sender's name", async () => {
    const messaging = fakeMessaging();
    await seedMatch();
    await giveToken("b", "token-b");

    const outcome = await handleMessageCreated(db, messaging, {
      matchId: "a_b",
      senderId: "a",
      text: "Coffee to swap tips?",
    });

    assert.equal(outcome, "notified");
    const match = await db.doc("matches/a_b").get();
    assert.equal(match.get("lastMessage"), "Coffee to swap tips?");
    assert.deepEqual(match.get("unread"), {a: 0, b: 1});
    assert.deepEqual(match.get("typing"), {});
    assert.ok(match.get("lastMessageAt") instanceof Timestamp);

    assert.equal(messaging.sent.length, 1);
    assert.deepEqual(messaging.sent[0].tokens, ["token-b"]);
    assert.equal(messaging.sent[0].notification.title, "Aanya");
    assert.deepEqual(messaging.sent[0].data, {type: "message", matchId: "a_b"});
  });

  test("unread counts add up and long messages are cut to 50 characters", async () => {
    const messaging = fakeMessaging();
    await seedMatch({unread: {a: 0, b: 2}});
    await giveToken("b", "token-b");

    await handleMessageCreated(db, messaging, {matchId: "a_b", senderId: "a", text: "x".repeat(80)});

    const match = await db.doc("matches/a_b").get();
    assert.equal(match.get("unread").b, 3);
    assert.equal(match.get("lastMessage"), `${"x".repeat(50)}…`);
    assert.equal(messaging.sent[0].notification.body, `${"x".repeat(50)}…`);
  });

  test("no push is sent when either user has blocked the other", async () => {
    const messaging = fakeMessaging();
    await seedMatch();
    await giveToken("b", "token-b");
    await db.doc("blocks/b_a").set({blockerId: "b", blockedId: "a"});

    const outcome = await handleMessageCreated(db, messaging, {
      matchId: "a_b",
      senderId: "a",
      text: "Hello?",
    });

    assert.equal(outcome, "updated");
    assert.equal(messaging.sent.length, 0);
  });

  test("no push is sent to someone who muted notifications", async () => {
    const messaging = fakeMessaging();
    await seedMatch();
    await db.doc("users/b/private/data").set({fcmTokens: ["token-b"], notificationsMuted: true});

    await handleMessageCreated(db, messaging, {matchId: "a_b", senderId: "a", text: "Hello"});

    assert.equal(messaging.sent.length, 0);
    assert.equal((await db.doc("matches/a_b").get()).get("unread").b, 1);
  });

  test("an ended match is left untouched", async () => {
    const messaging = fakeMessaging();
    await seedMatch({isActive: false});

    const outcome = await handleMessageCreated(db, messaging, {
      matchId: "a_b",
      senderId: "a",
      text: "Still there?",
    });

    assert.equal(outcome, "inactive");
    assert.equal((await db.doc("matches/a_b").get()).get("lastMessage"), null);
  });

  test("a message from someone outside the match is ignored", async () => {
    const messaging = fakeMessaging();
    await seedMatch();

    const outcome = await handleMessageCreated(db, messaging, {
      matchId: "a_b",
      senderId: "intruder",
      text: "Hi",
    });

    assert.equal(outcome, "ignored");
    assert.deepEqual((await db.doc("matches/a_b").get()).get("unread"), {a: 0, b: 0});
  });
});

describe("onMessageUpdated", () => {
  async function seedChat() {
    await db.doc("matches/a_b").set({users: ["a", "b"], isActive: true, lastMessage: "second"});
    await db.doc("matches/a_b/messages/m1").set({
      senderId: "a",
      text: "first",
      createdAt: Timestamp.fromDate(new Date("2026-10-10T10:00:00Z")),
    });
    await db.doc("matches/a_b/messages/m2").set({
      senderId: "a",
      text: "second",
      createdAt: Timestamp.fromDate(new Date("2026-10-10T10:05:00Z")),
    });
  }

  const deleted = (messageId) => ({
    matchId: "a_b",
    messageId,
    wasDeletedForEveryone: false,
    isDeletedForEveryone: true,
  });

  test("deleting the newest message for everyone replaces the preview", async () => {
    await seedChat();
    assert.equal(await handleMessageUpdated(db, deleted("m2")), true);
    assert.equal((await db.doc("matches/a_b").get()).get("lastMessage"), DELETED_MESSAGE_PREVIEW);
  });

  test("deleting an older message leaves the preview alone", async () => {
    await seedChat();
    assert.equal(await handleMessageUpdated(db, deleted("m1")), false);
    assert.equal((await db.doc("matches/a_b").get()).get("lastMessage"), "second");
  });

  test("other changes, such as read receipts, are ignored", async () => {
    await seedChat();
    const receipt = {matchId: "a_b", messageId: "m2", wasDeletedForEveryone: undefined, isDeletedForEveryone: undefined};
    assert.equal(await handleMessageUpdated(db, receipt), false);
    assert.equal((await db.doc("matches/a_b").get()).get("lastMessage"), "second");
  });
});
