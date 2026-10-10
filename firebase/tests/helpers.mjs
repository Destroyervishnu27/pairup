import {readFileSync} from "node:fs";
import {initializeTestEnvironment} from "@firebase/rules-unit-testing";
import {Timestamp} from "firebase/firestore";

/** Starts a rules test environment against the running emulators. */
export function createTestEnv() {
  return initializeTestEnvironment({
    projectId: "demo-pairup",
    firestore: {rules: readFileSync(new URL("../firestore.rules", import.meta.url), "utf8")},
    storage: {rules: readFileSync(new URL("../storage.rules", import.meta.url), "utf8")},
  });
}

/** Firestore signed in as `uid`, optionally with an admin role claim. */
export function dbAs(env, uid, role) {
  return env.authenticatedContext(uid, role ? {role} : {}).firestore();
}

/** Date of birth of someone who is `years` old today (birthday already passed). */
export function dobForAge(years) {
  const now = new Date();
  return Timestamp.fromDate(new Date(Date.UTC(now.getUTCFullYear() - years, 0, 1)));
}

/** A profile that passes every onboarding check. */
export function completeProfile(overrides = {}) {
  return {
    name: "Aanya",
    age: 26,
    gender: "woman",
    interestedIn: ["man"],
    bio: "Hello",
    interests: ["Coffee", "Travel", "Music"],
    photos: ["a.jpg", "b.jpg"],
    geohash: "tsqdx",
    maxDistanceKm: 50,
    isActive: true,
    profileComplete: true,
    ...overrides,
  };
}

/** Writes documents with rules disabled, to set up a test. */
export async function seed(env, docs) {
  await env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    for (const [path, data] of Object.entries(docs)) {
      await db.doc(path).set(data);
    }
  });
}
