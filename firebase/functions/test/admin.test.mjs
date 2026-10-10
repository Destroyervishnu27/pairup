// Tests for the callable and scheduled Functions, run against the emulators:
//   firebase emulators:exec --only firestore,auth --project demo-pairup "npm --prefix firebase/functions test"
import assert from "node:assert/strict";
import {beforeEach, describe, test} from "node:test";
import {initializeApp} from "firebase-admin/app";
import {getAuth} from "firebase-admin/auth";
import {Timestamp, getFirestore} from "firebase-admin/firestore";
import {deleteAccount} from "../lib/account.js";
import {banUser, listAdmins, setAdminRole} from "../lib/admin.js";
import {broadcastPush} from "../lib/broadcast.js";
import {handlePhotoUploaded, isFlagged, ownerOfPhoto} from "../lib/photos.js";
import {aggregateDailyStats, istDay, istDayBounds} from "../lib/stats.js";

assert.ok(process.env.FIRESTORE_EMULATOR_HOST, "Run these tests through the Firestore emulator");
assert.ok(process.env.FIREBASE_AUTH_EMULATOR_HOST, "Run these tests through the Auth emulator");

initializeApp({projectId: "demo-pairup"});
const db = getFirestore();
const auth = getAuth();

const superAdmin = {uid: "boss", role: "superAdmin"};
const moderator = {uid: "mod", role: "moderator"};
const viewer = {uid: "view", role: "viewer"};
const user = {uid: "alice"};

async function clearEmulators() {
  const firestore = process.env.FIRESTORE_EMULATOR_HOST;
  const authHost = process.env.FIREBASE_AUTH_EMULATOR_HOST;
  await Promise.all([
    fetch(`http://${firestore}/emulator/v1/projects/demo-pairup/databases/(default)/documents`, {
      method: "DELETE",
    }),
    fetch(`http://${authHost}/emulator/v1/projects/demo-pairup/accounts`, {method: "DELETE"}),
  ]);
}

/** Asserts that a callable rejects with the given HttpsError code. */
async function rejectsWith(promise, code) {
  await assert.rejects(promise, (error) => {
    assert.equal(error.code, code);
    return true;
  });
}

function fakeMessaging() {
  const sent = [];
  return {
    sent,
    async sendEachForMulticast(message) {
      sent.push(message);
      return {successCount: message.tokens.length, failureCount: 0, responses: []};
    },
  };
}

beforeEach(clearEmulators);

describe("setAdminRole", () => {
  test("a superAdmin can grant and remove a role", async () => {
    await auth.createUser({uid: "newmod", email: "mod@example.com"});

    const granted = await setAdminRole(auth, superAdmin, {email: "mod@example.com", role: "moderator"});
    assert.deepEqual(granted, {uid: "newmod", role: "moderator"});
    assert.equal((await auth.getUser("newmod")).customClaims.role, "moderator");

    await setAdminRole(auth, superAdmin, {email: "mod@example.com", role: null});
    assert.equal((await auth.getUser("newmod")).customClaims.role, undefined);
  });

  test("only a superAdmin may assign roles", async () => {
    await auth.createUser({uid: "x", email: "x@example.com"});
    const data = {email: "x@example.com", role: "superAdmin"};
    await rejectsWith(setAdminRole(auth, moderator, data), "permission-denied");
    await rejectsWith(setAdminRole(auth, user, data), "permission-denied");
    await rejectsWith(setAdminRole(auth, undefined, data), "unauthenticated");
  });

  test("unknown roles and unknown emails are rejected", async () => {
    await auth.createUser({uid: "x", email: "x@example.com"});
    await rejectsWith(
      setAdminRole(auth, superAdmin, {email: "x@example.com", role: "owner"}),
      "invalid-argument",
    );
    await rejectsWith(
      setAdminRole(auth, superAdmin, {email: "nobody@example.com", role: "viewer"}),
      "not-found",
    );
  });

  test("a superAdmin cannot demote themselves", async () => {
    await auth.createUser({uid: "boss", email: "boss@example.com"});
    await rejectsWith(
      setAdminRole(auth, superAdmin, {email: "boss@example.com", role: null}),
      "failed-precondition",
    );
  });
});

test("listAdmins returns only accounts with a role, to superAdmins only", async () => {
  await auth.createUser({uid: "a", email: "a@example.com"});
  await auth.createUser({uid: "b", email: "b@example.com"});
  await auth.createUser({uid: "c", email: "c@example.com"});
  await auth.setCustomUserClaims("a", {role: "viewer"});
  await auth.setCustomUserClaims("b", {role: "superAdmin"});

  const admins = await listAdmins(auth, superAdmin);
  assert.deepEqual(
    admins.map((admin) => [admin.email, admin.role]),
    [["a@example.com", "viewer"], ["b@example.com", "superAdmin"]],
  );
  await rejectsWith(listAdmins(auth, moderator), "permission-denied");
});

describe("banUser", () => {
  beforeEach(async () => {
    await auth.createUser({uid: "bob"});
    await db.doc("users/bob").set({name: "Bob", isActive: true, isBanned: false});
  });

  test("a moderator can ban: the profile is flagged and the account disabled", async () => {
    assert.deepEqual(await banUser(db, auth, moderator, {uid: "bob"}), {uid: "bob", banned: true});

    const profile = await db.doc("users/bob").get();
    assert.equal(profile.get("isBanned"), true);
    assert.equal(profile.get("isActive"), false);
    assert.equal((await auth.getUser("bob")).disabled, true);
  });

  test("an unban restores the profile and the account", async () => {
    await banUser(db, auth, moderator, {uid: "bob"});
    await banUser(db, auth, moderator, {uid: "bob", banned: false});

    assert.equal((await db.doc("users/bob").get()).get("isBanned"), false);
    assert.equal((await auth.getUser("bob")).disabled, false);
  });

  test("viewers and normal users cannot ban, and nobody can ban themselves", async () => {
    await rejectsWith(banUser(db, auth, viewer, {uid: "bob"}), "permission-denied");
    await rejectsWith(banUser(db, auth, user, {uid: "bob"}), "permission-denied");
    await rejectsWith(banUser(db, auth, moderator, {uid: "mod"}), "failed-precondition");
    await rejectsWith(banUser(db, auth, moderator, {uid: "ghost"}), "not-found");
  });
});

describe("deleteAccount", () => {
  let deletedFolders;
  const deleteFolder = async (prefix) => {
    deletedFolders.push(prefix);
  };

  beforeEach(async () => {
    deletedFolders = [];
    await auth.createUser({uid: "alice"});
    await auth.createUser({uid: "bob"});
    await db.doc("users/alice").set({name: "Alice"});
    await db.doc("users/alice/private/data").set({phone: "+910000000000"});
    await db.doc("users/alice/swipes/bob").set({direction: "like"});
    await db.doc("users/bob").set({name: "Bob"});
    await db.doc("users/bob/swipes/alice").set({direction: "like"});
    await db.doc("matches/alice_bob").set({users: ["alice", "bob"], isActive: true});
    await db.doc("matches/alice_bob/messages/m1").set({senderId: "alice", text: "Hi"});
    await db.doc("matches/bob_carol").set({users: ["bob", "carol"], isActive: true});
    await db.doc("blocks/alice_dave").set({blockerId: "alice", blockedId: "dave"});
    await db.doc("blocks/erin_alice").set({blockerId: "erin", blockedId: "alice"});
    await db.doc("reports/r1").set({reporterId: "bob", reportedId: "alice", status: "open"});
  });

  test("a user deletes their own account and everything stored about them", async () => {
    assert.deepEqual(await deleteAccount(db, auth, deleteFolder, user, {}), {uid: "alice"});

    for (const path of [
      "users/alice",
      "users/alice/private/data",
      "users/alice/swipes/bob",
      "matches/alice_bob",
      "matches/alice_bob/messages/m1",
      "blocks/alice_dave",
      "blocks/erin_alice",
    ]) {
      assert.equal((await db.doc(path).get()).exists, false, `${path} should be gone`);
    }
    assert.deepEqual(deletedFolders, ["users/alice/"]);
    await assert.rejects(auth.getUser("alice"));
  });

  test("other people's data and the moderation history are untouched", async () => {
    await deleteAccount(db, auth, deleteFolder, user, {});

    assert.equal((await db.doc("users/bob").get()).exists, true);
    assert.equal((await db.doc("matches/bob_carol").get()).exists, true);
    assert.equal((await db.doc("reports/r1").get()).exists, true);
    assert.equal((await auth.getUser("bob")).uid, "bob");
  });

  test("a user cannot delete someone else, but a moderator can", async () => {
    await rejectsWith(deleteAccount(db, auth, deleteFolder, user, {uid: "bob"}), "permission-denied");
    await rejectsWith(deleteAccount(db, auth, deleteFolder, viewer, {uid: "bob"}), "permission-denied");
    await rejectsWith(deleteAccount(db, auth, deleteFolder, undefined, {}), "unauthenticated");

    await deleteAccount(db, auth, deleteFolder, moderator, {uid: "bob"});
    assert.equal((await db.doc("users/bob").get()).exists, false);
  });
});

describe("aggregateDailyStats", () => {
  test("an IST day starts at 18:30 UTC the day before", () => {
    assert.equal(istDay(new Date("2026-10-09T18:29:59Z")), "2026-10-09");
    assert.equal(istDay(new Date("2026-10-09T18:30:00Z")), "2026-10-10");
    const {start, end} = istDayBounds("2026-10-10");
    assert.equal(start.toISOString(), "2026-10-09T18:30:00.000Z");
    assert.equal(end.toISOString(), "2026-10-10T18:30:00.000Z");
  });

  test("counts sign-ups, active users, matches and reports per IST day", async () => {
    const at = (iso) => Timestamp.fromDate(new Date(iso));
    // 9 Oct IST
    await db.doc("users/u1").set({createdAt: at("2026-10-09T06:00:00Z"), lastActive: at("2026-10-10T07:00:00Z")});
    // 10 Oct IST (after 18:30 UTC on the 9th)
    await db.doc("users/u2").set({createdAt: at("2026-10-09T19:00:00Z"), lastActive: at("2026-10-10T07:00:00Z")});
    await db.doc("users/u3").set({createdAt: at("2026-10-10T05:00:00Z"), lastActive: at("2026-10-09T06:00:00Z")});
    await db.doc("matches/a_b").set({createdAt: at("2026-10-10T06:00:00Z")});
    await db.doc("reports/r1").set({createdAt: at("2026-10-10T06:30:00Z")});
    await db.doc("reports/r2").set({createdAt: at("2026-10-09T06:30:00Z")});

    await aggregateDailyStats(db, new Date("2026-10-10T08:00:00Z"));

    assert.deepEqual((await db.doc("stats/daily_2026-10-10").get()).data(), {
      signups: 2,
      activeUsers: 2,
      matches: 1,
      reports: 1,
    });
    assert.deepEqual((await db.doc("stats/daily_2026-10-09").get()).data(), {
      signups: 1,
      activeUsers: 1,
      matches: 0,
      reports: 1,
    });
  });
});

describe("onPhotoUploaded", () => {
  const clean = {adult: "VERY_UNLIKELY", violence: "UNLIKELY", racy: "POSSIBLE"};
  const explicit = {adult: "VERY_LIKELY", violence: "UNLIKELY", racy: "LIKELY"};
  const path = "users/alice/photos/2.jpg";
  const urlFor = (p) =>
    `https://firebasestorage.googleapis.com/v0/b/bucket/o/${encodeURIComponent(p)}?alt=media`;

  beforeEach(async () => {
    await db.doc("users/alice").set({photos: [urlFor("users/alice/photos/1.jpg"), urlFor(path)]});
  });

  test("flags explicit and violent content, and only very likely racy content", () => {
    assert.equal(isFlagged(explicit), true);
    assert.equal(isFlagged({...clean, violence: "LIKELY"}), true);
    assert.equal(isFlagged({...clean, racy: "LIKELY"}), false);
    assert.equal(isFlagged({...clean, racy: "VERY_LIKELY"}), true);
    assert.equal(isFlagged(clean), false);
  });

  test("recognises profile photo paths only", () => {
    assert.equal(ownerOfPhoto(path), "alice");
    assert.equal(ownerOfPhoto("users/alice/other/2.jpg"), null);
    assert.equal(ownerOfPhoto("chat/alice/2.jpg"), null);
  });

  test("a clean photo stays on the profile", async () => {
    const outcome = await handlePhotoUploaded(db, async () => clean, {
      bucket: "bucket",
      name: path,
      contentType: "image/jpeg",
    });

    assert.equal(outcome, "clean");
    assert.equal((await db.doc("users/alice").get()).get("photos").length, 2);
    assert.equal((await db.collection("photoReviews").get()).size, 0);
  });

  test("a flagged photo is hidden and queued for review", async () => {
    const scanned = [];
    const outcome = await handlePhotoUploaded(
      db,
      async (uri) => {
        scanned.push(uri);
        return explicit;
      },
      {bucket: "bucket", name: path, contentType: "image/jpeg"},
    );

    assert.equal(outcome, "flagged");
    assert.deepEqual(scanned, ["gs://bucket/users/alice/photos/2.jpg"]);
    assert.deepEqual((await db.doc("users/alice").get()).get("photos"), [
      urlFor("users/alice/photos/1.jpg"),
    ]);

    const review = (await db.collection("photoReviews").get()).docs[0].data();
    assert.equal(review.uid, "alice");
    assert.equal(review.storagePath, path);
    assert.equal(review.photoUrl, urlFor(path));
    assert.equal(review.status, "pending");
    assert.equal(review.adult, "VERY_LIKELY");
  });

  test("files that are not profile images are not scanned", async () => {
    let scans = 0;
    const scan = async () => {
      scans++;
      return explicit;
    };
    assert.equal(
      await handlePhotoUploaded(db, scan, {bucket: "b", name: "other/x.jpg", contentType: "image/jpeg"}),
      "ignored",
    );
    assert.equal(
      await handlePhotoUploaded(db, scan, {bucket: "b", name: path, contentType: "application/pdf"}),
      "ignored",
    );
    assert.equal(scans, 0);
  });
});

describe("broadcastPush", () => {
  beforeEach(async () => {
    const people = [
      ["u1", {isActive: true, city: "Jaipur", gender: "woman", age: 24}, ["t1"]],
      ["u2", {isActive: true, city: "Jaipur", gender: "man", age: 31}, ["t2a", "t2b"]],
      ["u3", {isActive: true, city: "Delhi", gender: "woman", age: 28}, ["t3"]],
      ["u4", {isActive: false, city: "Jaipur", gender: "woman", age: 25}, ["t4"]],
      ["u5", {isActive: true, city: "Jaipur", gender: "woman", age: 26, isBanned: true}, ["t5"]],
    ];
    for (const [uid, profile, tokens] of people) {
      await db.doc(`users/${uid}`).set(profile);
      await db.doc(`users/${uid}/private/data`).set({fcmTokens: tokens});
    }
  });

  test("reaches every active, unbanned user by default", async () => {
    const messaging = fakeMessaging();
    const result = await broadcastPush(db, messaging, superAdmin, {title: "Hello", body: "News"});

    assert.deepEqual(result, {users: 3, delivered: 4, failed: 0});
    assert.deepEqual([...messaging.sent[0].tokens].sort(), ["t1", "t2a", "t2b", "t3"]);
    assert.deepEqual(messaging.sent[0].notification, {title: "Hello", body: "News"});
  });

  test("narrows to a segment by city, gender and age", async () => {
    const messaging = fakeMessaging();
    const result = await broadcastPush(db, messaging, superAdmin, {
      title: "Hello",
      body: "News",
      segment: {city: "Jaipur", gender: "woman", minAge: 18, maxAge: 30},
    });

    assert.deepEqual(result, {users: 1, delivered: 1, failed: 0});
    assert.deepEqual(messaging.sent[0].tokens, ["t1"]);
  });

  test("sends nothing when the segment is empty", async () => {
    const messaging = fakeMessaging();
    const result = await broadcastPush(db, messaging, superAdmin, {
      title: "Hello",
      body: "News",
      segment: {city: "Mumbai"},
    });

    assert.deepEqual(result, {users: 0, delivered: 0, failed: 0});
    assert.equal(messaging.sent.length, 0);
  });

  test("is limited to superAdmins and validates its input", async () => {
    const messaging = fakeMessaging();
    const valid = {title: "Hello", body: "News"};
    await rejectsWith(broadcastPush(db, messaging, moderator, valid), "permission-denied");
    await rejectsWith(broadcastPush(db, messaging, superAdmin, {title: "", body: "News"}), "invalid-argument");
    await rejectsWith(
      broadcastPush(db, messaging, superAdmin, {...valid, segment: {minAge: 16}}),
      "invalid-argument",
    );
    await rejectsWith(
      broadcastPush(db, messaging, superAdmin, {...valid, segment: {gender: "robot"}}),
      "invalid-argument",
    );
    assert.equal(messaging.sent.length, 0);
  });
});
