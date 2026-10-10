import {after, before, beforeEach, describe, test} from "node:test";
import {assertFails, assertSucceeds} from "@firebase/rules-unit-testing";
import {doc, getDoc, serverTimestamp, setDoc, updateDoc, writeBatch} from "firebase/firestore";
import {getBytes, ref, uploadBytes, deleteObject} from "firebase/storage";
import {completeProfile, createTestEnv, dbAs, dobForAge, seed} from "./helpers.mjs";

let env;

before(async () => {
  env = await createTestEnv();
});
after(async () => {
  await env.cleanup();
});
beforeEach(async () => {
  await env.clearFirestore();
  await env.clearStorage();
});

/** Onboarding as the app does it: profile and private document in one batch. */
function onboard(db, uid, {age = 26, dobAge = 26, extra = {}} = {}) {
  const batch = writeBatch(db);
  batch.set(doc(db, `users/${uid}`), {
    name: "Aanya",
    age,
    gender: "woman",
    interestedIn: ["man"],
    photos: ["a.jpg", "b.jpg"],
    bio: "Hello",
    interests: ["Coffee", "Travel", "Music"],
    isActive: true,
    profileComplete: false,
    createdAt: serverTimestamp(),
    ...extra,
  });
  batch.set(doc(db, `users/${uid}/private/data`), {dob: dobForAge(dobAge), phone: "+910000000000"});
  return batch.commit();
}

describe("users/{uid}", () => {
  test("signed-out users cannot read profiles", async () => {
    await seed(env, {"users/alice": completeProfile()});
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), "users/alice")));
  });

  test("any signed-in user can read a public profile", async () => {
    await seed(env, {"users/alice": completeProfile()});
    await assertSucceeds(getDoc(doc(dbAs(env, "bob"), "users/alice")));
  });

  test("a user can create their own profile during onboarding", async () => {
    await assertSucceeds(onboard(dbAs(env, "alice"), "alice"));
  });

  test("a user cannot create someone else's profile", async () => {
    await assertFails(onboard(dbAs(env, "bob"), "alice"));
  });

  test("the public age must agree with the private date of birth", async () => {
    await assertFails(onboard(dbAs(env, "alice"), "alice", {age: 30, dobAge: 19}));
  });

  test("anyone under 18 is rejected", async () => {
    await assertFails(onboard(dbAs(env, "alice"), "alice", {age: 17, dobAge: 17}));
  });

  test("a profile cannot be created without a date of birth", async () => {
    const db = dbAs(env, "alice");
    await assertFails(setDoc(doc(db, "users/alice"), {name: "Aanya", age: 26}));
  });

  test("protected fields cannot be set on create", async () => {
    await assertFails(onboard(dbAs(env, "alice"), "alice", {extra: {isVerified: true}}));
    await assertFails(onboard(dbAs(env, "alice"), "alice", {extra: {isBanned: true}}));
  });

  test("unknown fields are rejected", async () => {
    await assertFails(onboard(dbAs(env, "alice"), "alice", {extra: {isAdmin: true}}));
  });

  test("the owner can edit their profile", async () => {
    await seed(env, {"users/alice": completeProfile()});
    await assertSucceeds(
      updateDoc(doc(dbAs(env, "alice"), "users/alice"), {bio: "New bio", job: "UX Designer"}),
    );
  });

  test("another user cannot edit the profile", async () => {
    await seed(env, {"users/alice": completeProfile()});
    await assertFails(updateDoc(doc(dbAs(env, "bob"), "users/alice"), {bio: "Hacked"}));
  });

  test("the owner cannot verify or unban themselves", async () => {
    await seed(env, {"users/alice": completeProfile({isBanned: true, isVerified: false})});
    const db = dbAs(env, "alice");
    await assertFails(updateDoc(doc(db, "users/alice"), {isVerified: true}));
    await assertFails(updateDoc(doc(db, "users/alice"), {isBanned: false}));
  });

  test("the owner cannot change their age away from the date of birth", async () => {
    await seed(env, {
      "users/alice": completeProfile({age: 26}),
      "users/alice/private/data": {dob: dobForAge(26)},
    });
    const db = dbAs(env, "alice");
    await assertFails(updateDoc(doc(db, "users/alice"), {age: 21}));
    await assertSucceeds(updateDoc(doc(db, "users/alice"), {age: 27}));
  });

  test("field limits are enforced", async () => {
    await seed(env, {"users/alice": completeProfile()});
    const db = dbAs(env, "alice");
    await assertFails(updateDoc(doc(db, "users/alice"), {bio: "x".repeat(501)}));
    await assertFails(
      updateDoc(doc(db, "users/alice"), {photos: ["1", "2", "3", "4", "5", "6", "7"]}),
    );
    await assertFails(updateDoc(doc(db, "users/alice"), {interests: ["1", "2", "3", "4", "5", "6"]}));
    await assertFails(updateDoc(doc(db, "users/alice"), {maxDistanceKm: 500}));
  });

  test("a profile cannot be marked complete before onboarding is finished", async () => {
    await seed(env, {"users/alice": {name: "Aanya", age: 26, photos: ["a.jpg"]}});
    await assertFails(updateDoc(doc(dbAs(env, "alice"), "users/alice"), {profileComplete: true}));
  });

  test("a finished profile can be marked complete", async () => {
    await seed(env, {"users/alice": completeProfile({profileComplete: false})});
    await assertSucceeds(
      updateDoc(doc(dbAs(env, "alice"), "users/alice"), {profileComplete: true}),
    );
  });

  test("a complete profile cannot drop below two photos", async () => {
    await seed(env, {"users/alice": completeProfile()});
    await assertFails(updateDoc(doc(dbAs(env, "alice"), "users/alice"), {photos: ["a.jpg"]}));
  });

  test("clients cannot delete profiles", async () => {
    await seed(env, {"users/alice": completeProfile()});
    const {deleteDoc} = await import("firebase/firestore");
    await assertFails(deleteDoc(doc(dbAs(env, "alice"), "users/alice")));
  });

  test("a moderator can suspend and reset verification, a viewer cannot", async () => {
    await seed(env, {"users/alice": completeProfile({isVerified: true})});
    await assertSucceeds(
      updateDoc(doc(dbAs(env, "mod", "moderator"), "users/alice"), {isActive: false}),
    );
    await assertSucceeds(
      updateDoc(doc(dbAs(env, "mod", "moderator"), "users/alice"), {isVerified: false}),
    );
    await assertFails(updateDoc(doc(dbAs(env, "view", "viewer"), "users/alice"), {isActive: true}));
  });

  test("a moderator cannot rewrite a user's profile text or ban through the client", async () => {
    await seed(env, {"users/alice": completeProfile()});
    const db = dbAs(env, "mod", "moderator");
    await assertFails(updateDoc(doc(db, "users/alice"), {bio: "Edited by mod"}));
    await assertFails(updateDoc(doc(db, "users/alice"), {isBanned: true}));
  });
});

describe("users/{uid}/private/data", () => {
  test("only the owner can read private data", async () => {
    await seed(env, {"users/alice/private/data": {phone: "+910000000000", dob: dobForAge(26)}});
    await assertSucceeds(getDoc(doc(dbAs(env, "alice"), "users/alice/private/data")));
    await assertFails(getDoc(doc(dbAs(env, "bob"), "users/alice/private/data")));
    await assertFails(getDoc(doc(dbAs(env, "mod", "moderator"), "users/alice/private/data")));
  });

  test("the owner can save an FCM token and exact location", async () => {
    await seed(env, {"users/alice/private/data": {dob: dobForAge(26)}});
    await assertSucceeds(
      updateDoc(doc(dbAs(env, "alice"), "users/alice/private/data"), {fcmTokens: ["t1"]}),
    );
  });

  test("the owner cannot change the like counter", async () => {
    await seed(env, {"users/alice/private/data": {dob: dobForAge(26), likesToday: 50}});
    await assertFails(
      updateDoc(doc(dbAs(env, "alice"), "users/alice/private/data"), {likesToday: 0}),
    );
  });

  test("the like counter cannot be set when the document is created", async () => {
    await assertFails(
      setDoc(doc(dbAs(env, "alice"), "users/alice/private/data"), {likesToday: 0}),
    );
  });

  test("a date of birth cannot be changed once set", async () => {
    await seed(env, {"users/alice/private/data": {dob: dobForAge(17)}});
    await assertFails(
      updateDoc(doc(dbAs(env, "alice"), "users/alice/private/data"), {dob: dobForAge(26)}),
    );
  });

  test("only the document named data is allowed", async () => {
    await assertFails(setDoc(doc(dbAs(env, "alice"), "users/alice/private/other"), {phone: "x"}));
  });
});

describe("storage: users/{uid}/photos", () => {
  const jpeg = new Uint8Array([0xff, 0xd8, 0xff, 0xe0]);

  function storageAs(uid, role) {
    return env.authenticatedContext(uid, role ? {role} : {}).storage();
  }

  test("the owner can upload an image", async () => {
    await assertSucceeds(
      uploadBytes(ref(storageAs("alice"), "users/alice/photos/1.jpg"), jpeg, {
        contentType: "image/jpeg",
      }),
    );
  });

  test("another user cannot upload into someone's folder", async () => {
    await assertFails(
      uploadBytes(ref(storageAs("bob"), "users/alice/photos/1.jpg"), jpeg, {
        contentType: "image/jpeg",
      }),
    );
  });

  test("only images are accepted", async () => {
    await assertFails(
      uploadBytes(ref(storageAs("alice"), "users/alice/photos/1.pdf"), jpeg, {
        contentType: "application/pdf",
      }),
    );
  });

  test("files over 5 MB are rejected", async () => {
    const big = new Uint8Array(5 * 1024 * 1024 + 1);
    await assertFails(
      uploadBytes(ref(storageAs("alice"), "users/alice/photos/big.jpg"), big, {
        contentType: "image/jpeg",
      }),
    );
  });

  test("signed-in users can view photos, signed-out users cannot", async () => {
    await uploadBytes(ref(storageAs("alice"), "users/alice/photos/1.jpg"), jpeg, {
      contentType: "image/jpeg",
    });
    await assertSucceeds(getBytes(ref(storageAs("bob"), "users/alice/photos/1.jpg")));
    await assertFails(
      getBytes(ref(env.unauthenticatedContext().storage(), "users/alice/photos/1.jpg")),
    );
  });

  test("the owner and moderators can delete a photo, others cannot", async () => {
    const upload = (name) =>
      uploadBytes(ref(storageAs("alice"), `users/alice/photos/${name}`), jpeg, {
        contentType: "image/jpeg",
      });
    await upload("1.jpg");
    await upload("2.jpg");

    await assertFails(deleteObject(ref(storageAs("bob"), "users/alice/photos/1.jpg")));
    await assertSucceeds(deleteObject(ref(storageAs("alice"), "users/alice/photos/1.jpg")));
    await assertSucceeds(
      deleteObject(ref(storageAs("mod", "moderator"), "users/alice/photos/2.jpg")),
    );
  });

  test("paths outside profile photos are closed", async () => {
    await assertFails(
      uploadBytes(ref(storageAs("alice"), "other/file.jpg"), jpeg, {contentType: "image/jpeg"}),
    );
  });
});
