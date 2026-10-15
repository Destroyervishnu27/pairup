import {after, before, beforeEach, describe, test} from "node:test";
import {assertFails, assertSucceeds} from "@firebase/rules-unit-testing";
import {
  addDoc,
  arrayUnion,
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
} from "firebase/firestore";
import {createTestEnv, dbAs, seed} from "./helpers.mjs";

let env;

before(async () => {
  env = await createTestEnv();
});
after(async () => {
  await env.cleanup();
});
beforeEach(async () => {
  await env.clearFirestore();
});

const match = (overrides = {}) => ({
  users: ["alice", "bob"],
  isActive: true,
  lastMessage: null,
  unread: {alice: 2, bob: 0},
  typing: {},
  ...overrides,
});

describe("users/{uid}/swipes", () => {
  const like = () => ({direction: "like", createdAt: serverTimestamp()});

  test("a user can swipe on someone else", async () => {
    await assertSucceeds(setDoc(doc(dbAs(env, "alice"), "users/alice/swipes/bob"), like()));
  });

  test("a user cannot swipe on themselves or as someone else", async () => {
    await assertFails(setDoc(doc(dbAs(env, "alice"), "users/alice/swipes/alice"), like()));
    await assertFails(setDoc(doc(dbAs(env, "bob"), "users/alice/swipes/carol"), like()));
  });

  test("the direction must be like, pass or superlike", async () => {
    await assertFails(
      setDoc(doc(dbAs(env, "alice"), "users/alice/swipes/bob"), {
        direction: "megalike",
        createdAt: serverTimestamp(),
      }),
    );
  });

  test("extra fields and backdated swipes are rejected", async () => {
    const db = dbAs(env, "alice");
    await assertFails(setDoc(doc(db, "users/alice/swipes/bob"), {...like(), counted: true}));
    await assertFails(
      setDoc(doc(db, "users/alice/swipes/bob"), {direction: "like", createdAt: new Date(0)}),
    );
  });

  test("a swipe cannot be changed or deleted", async () => {
    await seed(env, {"users/alice/swipes/bob": {direction: "pass"}});
    const db = dbAs(env, "alice");
    await assertFails(updateDoc(doc(db, "users/alice/swipes/bob"), {direction: "like"}));
    await assertFails(deleteDoc(doc(db, "users/alice/swipes/bob")));
  });

  test("only the owner can read their swipes", async () => {
    await seed(env, {"users/alice/swipes/bob": {direction: "like"}});
    await assertSucceeds(getDoc(doc(dbAs(env, "alice"), "users/alice/swipes/bob")));
    await assertFails(getDoc(doc(dbAs(env, "bob"), "users/alice/swipes/bob")));
  });
});

describe("matches", () => {
  test("clients cannot create or delete matches", async () => {
    await assertFails(setDoc(doc(dbAs(env, "alice"), "matches/alice_bob"), match()));
    await seed(env, {"matches/alice_bob": match()});
    await assertFails(deleteDoc(doc(dbAs(env, "alice"), "matches/alice_bob")));
  });

  test("only the two users can read a match", async () => {
    await seed(env, {"matches/alice_bob": match()});
    await assertSucceeds(getDoc(doc(dbAs(env, "alice"), "matches/alice_bob")));
    await assertSucceeds(getDoc(doc(dbAs(env, "bob"), "matches/alice_bob")));
    await assertFails(getDoc(doc(dbAs(env, "carol"), "matches/alice_bob")));
  });

  test("a user can list their own matches", async () => {
    await seed(env, {"matches/alice_bob": match()});
    const db = dbAs(env, "alice");
    await assertSucceeds(
      getDocs(query(collection(db, "matches"), where("users", "array-contains", "alice"))),
    );
    await assertFails(
      getDocs(query(collection(db, "matches"), where("users", "array-contains", "bob"))),
    );
  });

  test("a user can clear their own unread count but not the other's", async () => {
    await seed(env, {"matches/alice_bob": match({unread: {alice: 2, bob: 3}})});
    const db = dbAs(env, "alice");
    await assertSucceeds(updateDoc(doc(db, "matches/alice_bob"), {"unread.alice": 0}));
    await assertFails(updateDoc(doc(db, "matches/alice_bob"), {"unread.bob": 0}));
    await assertFails(updateDoc(doc(db, "matches/alice_bob"), {"unread.alice": 99}));
  });

  test("a user can set and clear their own typing time only", async () => {
    await seed(env, {"matches/alice_bob": match()});
    const db = dbAs(env, "alice");
    await assertSucceeds(
      updateDoc(doc(db, "matches/alice_bob"), {"typing.alice": serverTimestamp()}),
    );
    await assertSucceeds(updateDoc(doc(db, "matches/alice_bob"), {"typing.alice": deleteField()}));
    await assertFails(updateDoc(doc(db, "matches/alice_bob"), {"typing.bob": serverTimestamp()}));
  });

  test("a user can delete the chat for themselves only", async () => {
    await seed(env, {"matches/alice_bob": match()});
    const db = dbAs(env, "alice");
    await assertSucceeds(
      updateDoc(doc(db, "matches/alice_bob"), {
        "clearedAt.alice": serverTimestamp(),
        "unread.alice": 0,
      }),
    );
    await assertFails(
      updateDoc(doc(db, "matches/alice_bob"), {"clearedAt.bob": serverTimestamp()}),
    );
    await assertFails(
      updateDoc(doc(db, "matches/alice_bob"), {"clearedAt.alice": new Date(0)}),
    );
  });

  test("a user can unmatch but not re-match or edit the summary", async () => {
    await seed(env, {"matches/alice_bob": match()});
    const db = dbAs(env, "alice");
    await assertFails(updateDoc(doc(db, "matches/alice_bob"), {lastMessage: "forged"}));
    await assertFails(updateDoc(doc(db, "matches/alice_bob"), {users: ["alice", "carol"]}));
    await assertSucceeds(updateDoc(doc(db, "matches/alice_bob"), {isActive: false}));
    await assertFails(updateDoc(doc(db, "matches/alice_bob"), {isActive: true}));
  });

  test("an outsider cannot update a match", async () => {
    await seed(env, {"matches/alice_bob": match()});
    await assertFails(updateDoc(doc(dbAs(env, "carol"), "matches/alice_bob"), {isActive: false}));
  });

  test("a moderator can read and deactivate a match", async () => {
    await seed(env, {"matches/alice_bob": match()});
    const db = dbAs(env, "mod", "moderator");
    await assertSucceeds(getDoc(doc(db, "matches/alice_bob")));
    await assertSucceeds(updateDoc(doc(db, "matches/alice_bob"), {isActive: false}));
  });
});

describe("matches/{id}/messages", () => {
  const message = (overrides = {}) => ({
    senderId: "alice",
    text: "Hi! Loved your travel pics",
    createdAt: serverTimestamp(),
    readBy: [],
    ...overrides,
  });

  beforeEach(async () => {
    await seed(env, {"matches/alice_bob": match()});
  });

  test("a participant can send a message", async () => {
    await assertSucceeds(
      addDoc(collection(dbAs(env, "alice"), "matches/alice_bob/messages"), message()),
    );
  });

  test("an outsider cannot send or read messages", async () => {
    const db = dbAs(env, "carol");
    await assertFails(
      addDoc(collection(db, "matches/alice_bob/messages"), message({senderId: "carol"})),
    );
    await assertFails(getDocs(collection(db, "matches/alice_bob/messages")));
  });

  test("a message cannot be sent in someone else's name", async () => {
    await assertFails(
      addDoc(collection(dbAs(env, "alice"), "matches/alice_bob/messages"), message({senderId: "bob"})),
    );
  });

  test("empty, oversized and pre-read messages are rejected", async () => {
    const messages = collection(dbAs(env, "alice"), "matches/alice_bob/messages");
    await assertFails(addDoc(messages, message({text: ""})));
    await assertFails(addDoc(messages, message({text: "x".repeat(1001)})));
    await assertFails(addDoc(messages, message({readBy: ["bob"]})));
    await assertFails(addDoc(messages, message({createdAt: new Date(0)})));
  });

  test("nobody can send into an ended match", async () => {
    await seed(env, {"matches/alice_bob": match({isActive: false})});
    await assertFails(
      addDoc(collection(dbAs(env, "alice"), "matches/alice_bob/messages"), message()),
    );
  });

  test("both participants can read the conversation", async () => {
    await seed(env, {"matches/alice_bob/messages/m1": {senderId: "alice", text: "Hi", readBy: []}});
    await assertSucceeds(getDocs(collection(dbAs(env, "bob"), "matches/alice_bob/messages")));
  });

  test("the receiver can mark a message read with their own uid only", async () => {
    await seed(env, {"matches/alice_bob/messages/m1": {senderId: "alice", text: "Hi", readBy: []}});
    const db = dbAs(env, "bob");
    await assertSucceeds(
      updateDoc(doc(db, "matches/alice_bob/messages/m1"), {readBy: arrayUnion("bob")}),
    );
    await assertFails(
      updateDoc(doc(db, "matches/alice_bob/messages/m1"), {readBy: arrayUnion("alice")}),
    );
  });

  test("anyone in the chat can hide a message for themselves only", async () => {
    await seed(env, {"matches/alice_bob/messages/m1": {senderId: "alice", text: "Hi", readBy: []}});
    const bob = dbAs(env, "bob");
    await assertSucceeds(
      updateDoc(doc(bob, "matches/alice_bob/messages/m1"), {deletedFor: arrayUnion("bob")}),
    );
    await assertFails(
      updateDoc(doc(bob, "matches/alice_bob/messages/m1"), {deletedFor: arrayUnion("alice")}),
    );
    await assertFails(
      updateDoc(doc(dbAs(env, "carol"), "matches/alice_bob/messages/m1"), {
        deletedFor: arrayUnion("carol"),
      }),
    );
  });

  test("only the sender can delete a message for everyone, and the text must go", async () => {
    await seed(env, {"matches/alice_bob/messages/m1": {senderId: "alice", text: "Hi", readBy: []}});
    const forEveryone = {deletedForEveryone: true, text: ""};
    await assertFails(updateDoc(doc(dbAs(env, "bob"), "matches/alice_bob/messages/m1"), forEveryone));
    await assertFails(
      updateDoc(doc(dbAs(env, "alice"), "matches/alice_bob/messages/m1"), {
        deletedForEveryone: true,
        text: "edited instead",
      }),
    );
    await assertSucceeds(
      updateDoc(doc(dbAs(env, "alice"), "matches/alice_bob/messages/m1"), forEveryone),
    );
  });

  test("a message cannot be edited or deleted", async () => {
    await seed(env, {"matches/alice_bob/messages/m1": {senderId: "alice", text: "Hi", readBy: []}});
    const db = dbAs(env, "alice");
    await assertFails(updateDoc(doc(db, "matches/alice_bob/messages/m1"), {text: "Edited"}));
    await assertFails(deleteDoc(doc(db, "matches/alice_bob/messages/m1")));
  });
});

describe("reports", () => {
  const report = (overrides = {}) => ({
    reporterId: "alice",
    reportedId: "bob",
    reason: "harassment",
    details: "abusive messages",
    status: "open",
    createdAt: serverTimestamp(),
    ...overrides,
  });

  test("a user can file a report", async () => {
    await assertSucceeds(addDoc(collection(dbAs(env, "alice"), "reports"), report()));
  });

  test("a report must be the reporter's own, about someone else, and open", async () => {
    const reports = collection(dbAs(env, "alice"), "reports");
    await assertFails(addDoc(reports, report({reporterId: "carol"})));
    await assertFails(addDoc(reports, report({reportedId: "alice"})));
    await assertFails(addDoc(reports, report({status: "closed"})));
    await assertFails(addDoc(reports, report({reason: "because"})));
    await assertFails(addDoc(reports, report({details: "x".repeat(501)})));
    await assertFails(addDoc(reports, report({action: "ban"})));
  });

  test("users cannot read reports, not even their own", async () => {
    await seed(env, {"reports/r1": {reporterId: "alice", reportedId: "bob", status: "open"}});
    await assertFails(getDoc(doc(dbAs(env, "alice"), "reports/r1")));
    await assertFails(getDoc(doc(dbAs(env, "bob"), "reports/r1")));
  });

  test("every admin role can read reports", async () => {
    await seed(env, {"reports/r1": {reporterId: "alice", reportedId: "bob", status: "open"}});
    for (const role of ["superAdmin", "moderator", "viewer"]) {
      await assertSucceeds(getDoc(doc(dbAs(env, "admin", role), "reports/r1")));
    }
  });

  test("a moderator can handle a report under their own name; a viewer cannot", async () => {
    await seed(env, {"reports/r1": {reporterId: "alice", reportedId: "bob", status: "open"}});
    const update = {status: "closed", action: "ban", handledBy: "mod"};
    await assertFails(updateDoc(doc(dbAs(env, "view", "viewer"), "reports/r1"), update));
    await assertFails(
      updateDoc(doc(dbAs(env, "mod", "moderator"), "reports/r1"), {...update, handledBy: "other"}),
    );
    await assertFails(
      updateDoc(doc(dbAs(env, "mod", "moderator"), "reports/r1"), {reportedId: "carol"}),
    );
    await assertSucceeds(updateDoc(doc(dbAs(env, "mod", "moderator"), "reports/r1"), update));
  });
});

describe("blocks", () => {
  const block = () => ({blockerId: "alice", blockedId: "bob", createdAt: serverTimestamp()});

  test("a user can block someone under the right document id", async () => {
    const db = dbAs(env, "alice");
    await assertSucceeds(setDoc(doc(db, "blocks/alice_bob"), block()));
    await assertFails(setDoc(doc(db, "blocks/wrong_id"), block()));
  });

  test("a user cannot block on behalf of someone else, or block themselves", async () => {
    await assertFails(setDoc(doc(dbAs(env, "carol"), "blocks/alice_bob"), block()));
    await assertFails(
      setDoc(doc(dbAs(env, "alice"), "blocks/alice_alice"), {
        blockerId: "alice",
        blockedId: "alice",
        createdAt: serverTimestamp(),
      }),
    );
  });

  test("both sides can see the block, others cannot", async () => {
    await seed(env, {"blocks/alice_bob": {blockerId: "alice", blockedId: "bob"}});
    await assertSucceeds(getDoc(doc(dbAs(env, "alice"), "blocks/alice_bob")));
    await assertSucceeds(
      getDocs(query(collection(dbAs(env, "bob"), "blocks"), where("blockedId", "==", "bob"))),
    );
    await assertFails(getDoc(doc(dbAs(env, "carol"), "blocks/alice_bob")));
  });

  test("only the blocker can remove the block", async () => {
    await seed(env, {"blocks/alice_bob": {blockerId: "alice", blockedId: "bob"}});
    await assertFails(deleteDoc(doc(dbAs(env, "bob"), "blocks/alice_bob")));
    await assertSucceeds(deleteDoc(doc(dbAs(env, "alice"), "blocks/alice_bob")));
  });
});

describe("admin data", () => {
  test("signed-in users can read app settings; only a superAdmin can change them", async () => {
    await seed(env, {"adminSettings/app": {dailyLikeLimit: 50}});
    await assertSucceeds(getDoc(doc(dbAs(env, "alice"), "adminSettings/app")));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), "adminSettings/app")));

    const change = {dailyLikeLimit: 9999};
    await assertFails(setDoc(doc(dbAs(env, "alice"), "adminSettings/app"), change));
    await assertFails(setDoc(doc(dbAs(env, "mod", "moderator"), "adminSettings/app"), change));
    await assertSucceeds(setDoc(doc(dbAs(env, "boss", "superAdmin"), "adminSettings/app"), change));
  });

  test("stats are readable by admins only and never writable", async () => {
    await seed(env, {"stats/daily_2026-10-09": {signups: 31}});
    await assertFails(getDoc(doc(dbAs(env, "alice"), "stats/daily_2026-10-09")));
    await assertSucceeds(getDoc(doc(dbAs(env, "view", "viewer"), "stats/daily_2026-10-09")));
    await assertFails(
      setDoc(doc(dbAs(env, "boss", "superAdmin"), "stats/daily_2026-10-09"), {signups: 0}),
    );
  });

  test("the photo review queue is for admins; moderators decide, nobody else writes", async () => {
    await seed(env, {"photoReviews/p1": {uid: "alice", status: "pending"}});
    const decision = {status: "removed", handledBy: "mod"};

    await assertFails(getDoc(doc(dbAs(env, "alice"), "photoReviews/p1")));
    await assertSucceeds(getDoc(doc(dbAs(env, "view", "viewer"), "photoReviews/p1")));
    await assertFails(updateDoc(doc(dbAs(env, "view", "viewer"), "photoReviews/p1"), decision));
    await assertFails(
      updateDoc(doc(dbAs(env, "mod", "moderator"), "photoReviews/p1"), {uid: "bob"}),
    );
    await assertSucceeds(updateDoc(doc(dbAs(env, "mod", "moderator"), "photoReviews/p1"), decision));
    await assertFails(
      setDoc(doc(dbAs(env, "mod", "moderator"), "photoReviews/p2"), {uid: "bob", status: "pending"}),
    );
  });

  test("a user requests verification for themselves; a moderator decides", async () => {
    const request = {selfieUrl: "selfie.jpg", status: "pending", createdAt: serverTimestamp()};
    await assertSucceeds(setDoc(doc(dbAs(env, "alice"), "verifications/alice"), request));
    await assertFails(setDoc(doc(dbAs(env, "alice"), "verifications/bob"), request));
    await assertFails(
      setDoc(doc(dbAs(env, "bob"), "verifications/bob"), {...request, status: "approved"}),
    );

    await assertSucceeds(getDoc(doc(dbAs(env, "alice"), "verifications/alice")));
    await assertFails(getDoc(doc(dbAs(env, "bob"), "verifications/alice")));
    await assertFails(
      updateDoc(doc(dbAs(env, "alice"), "verifications/alice"), {status: "approved"}),
    );
    await assertSucceeds(
      updateDoc(doc(dbAs(env, "mod", "moderator"), "verifications/alice"), {
        status: "approved",
        handledBy: "mod",
      }),
    );
  });

  test("a made-up role claim grants nothing", async () => {
    await seed(env, {"reports/r1": {reporterId: "alice", reportedId: "bob", status: "open"}});
    await assertFails(getDoc(doc(dbAs(env, "eve", "owner"), "reports/r1")));
  });

  test("collections without rules are closed", async () => {
    await assertFails(setDoc(doc(dbAs(env, "boss", "superAdmin"), "secrets/x"), {a: 1}));
  });
});
