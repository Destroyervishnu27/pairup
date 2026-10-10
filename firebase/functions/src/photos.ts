import {FieldValue} from "firebase-admin/firestore";
import type {Firestore} from "firebase-admin/firestore";
import {PHOTO_REVIEWS, USERS} from "./paths";

/** Likelihood levels returned by Cloud Vision SafeSearch, weakest first. */
const LIKELIHOODS = [
  "UNKNOWN",
  "VERY_UNLIKELY",
  "UNLIKELY",
  "POSSIBLE",
  "LIKELY",
  "VERY_LIKELY",
] as const;
export type Likelihood = (typeof LIKELIHOODS)[number];

export interface SafeSearchResult {
  adult: Likelihood;
  violence: Likelihood;
  racy: Likelihood;
}

/** Scans an image in Cloud Storage; implemented by Cloud Vision in production. */
export type SafeSearch = (gcsUri: string) => Promise<SafeSearchResult | null>;

function atLeast(value: Likelihood, threshold: Likelihood): boolean {
  return LIKELIHOODS.indexOf(value) >= LIKELIHOODS.indexOf(threshold);
}

/** Explicit or violent content is held for review; "racy" alone only when very likely. */
export function isFlagged(result: SafeSearchResult): boolean {
  return (
    atLeast(result.adult, "LIKELY") ||
    atLeast(result.violence, "LIKELY") ||
    atLeast(result.racy, "VERY_LIKELY")
  );
}

/** `users/{uid}/photos/{file}` -> uid, or null for any other path. */
export function ownerOfPhoto(path: string): string | null {
  const match = /^users\/([^/]+)\/photos\/[^/]+$/.exec(path);
  return match ? match[1] : null;
}

export type PhotoOutcome = "ignored" | "clean" | "flagged";

/**
 * Scans a newly uploaded profile photo. A flagged photo is taken off the
 * profile and queued in `photoReviews` for a moderator to approve or remove.
 */
export async function handlePhotoUploaded(
  db: Firestore,
  safeSearch: SafeSearch,
  object: {bucket: string; name: string; contentType?: string},
): Promise<PhotoOutcome> {
  const uid = ownerOfPhoto(object.name);
  if (uid === null || !(object.contentType ?? "").startsWith("image/")) return "ignored";

  const result = await safeSearch(`gs://${object.bucket}/${object.name}`);
  if (result === null || !isFlagged(result)) return "clean";

  // Download URLs contain the URL-encoded storage path.
  const encodedPath = encodeURIComponent(object.name);
  const userRef = db.doc(`${USERS}/${uid}`);

  const hiddenUrl = await db.runTransaction(async (tx) => {
    const photos: string[] = (await tx.get(userRef)).get("photos") ?? [];
    const flagged = photos.find((url) => url.includes(encodedPath)) ?? null;
    if (flagged !== null) {
      tx.update(userRef, {photos: photos.filter((url) => url !== flagged)});
    }
    return flagged;
  });

  await db.collection(PHOTO_REVIEWS).add({
    uid,
    storagePath: object.name,
    photoUrl: hiddenUrl,
    adult: result.adult,
    violence: result.violence,
    racy: result.racy,
    status: "pending",
    createdAt: FieldValue.serverTimestamp(),
  });
  return "flagged";
}
