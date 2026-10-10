import type {Firestore, Query} from "firebase-admin/firestore";
import type {Messaging} from "firebase-admin/messaging";
import {HttpsError} from "firebase-functions/v2/https";
import {type Caller, requireRole, requireString} from "./admin";
import {USERS, privateRef} from "./paths";

/** Who a broadcast goes to; an empty segment means every active user. */
export interface Segment {
  city?: string;
  gender?: string;
  minAge?: number;
  maxAge?: number;
}

/** FCM accepts at most this many tokens per multicast call. */
const FCM_BATCH = 500;
const MAX_TITLE = 60;
const MAX_BODY = 200;

function parseSegment(raw: unknown): Segment {
  if (raw === undefined || raw === null) return {};
  if (typeof raw !== "object") throw new HttpsError("invalid-argument", "segment must be an object.");
  const {city, gender, minAge, maxAge} = raw as Record<string, unknown>;

  const segment: Segment = {};
  if (typeof city === "string" && city.trim() !== "") segment.city = city.trim();
  if (gender !== undefined && gender !== null && gender !== "") {
    if (!["man", "woman", "other"].includes(gender as string)) {
      throw new HttpsError("invalid-argument", "gender must be man, woman or other.");
    }
    segment.gender = gender as string;
  }
  for (const [key, value] of [["minAge", minAge], ["maxAge", maxAge]] as const) {
    if (value === undefined || value === null) continue;
    if (typeof value !== "number" || !Number.isInteger(value) || value < 18) {
      throw new HttpsError("invalid-argument", `${key} must be a whole number of 18 or more.`);
    }
    segment[key] = value;
  }
  if (segment.minAge !== undefined && segment.maxAge !== undefined && segment.minAge > segment.maxAge) {
    throw new HttpsError("invalid-argument", "minAge cannot be greater than maxAge.");
  }
  return segment;
}

/**
 * Sends a push to all active users or to a segment (city, gender, age).
 * SuperAdmin only. Returns how many users matched and how many devices were reached.
 */
export async function broadcastPush(
  db: Firestore,
  messaging: Messaging,
  caller: Caller | undefined,
  data: {title?: unknown; body?: unknown; segment?: unknown},
): Promise<{users: number; delivered: number; failed: number}> {
  requireRole(caller, ["superAdmin"]);
  const title = requireString(data.title, "title");
  const body = requireString(data.body, "body");
  if (title.length > MAX_TITLE || body.length > MAX_BODY) {
    throw new HttpsError("invalid-argument", `Keep the title under ${MAX_TITLE} and the body under ${MAX_BODY} characters.`);
  }
  const segment = parseSegment(data.segment);

  // Equality filters run on the server; the age range is applied below so no
  // extra composite index is needed.
  let query: Query = db.collection(USERS).where("isActive", "==", true);
  if (segment.city) query = query.where("city", "==", segment.city);
  if (segment.gender) query = query.where("gender", "==", segment.gender);

  const users = (await query.select("age", "isBanned").get()).docs.filter((doc) => {
    const age: number = doc.get("age") ?? 0;
    if (doc.get("isBanned") === true) return false;
    if (segment.minAge !== undefined && age < segment.minAge) return false;
    if (segment.maxAge !== undefined && age > segment.maxAge) return false;
    return true;
  });

  const tokens: string[] = [];
  const privateDocs = users.length === 0
    ? []
    : await db.getAll(...users.map((doc) => privateRef(db, doc.id)));
  for (const doc of privateDocs) {
    // People who switched notifications off are left out.
    if (doc.get("notificationsMuted") === true) continue;
    tokens.push(...((doc.get("fcmTokens") as string[] | undefined) ?? []));
  }

  let delivered = 0;
  let failed = 0;
  for (let i = 0; i < tokens.length; i += FCM_BATCH) {
    const response = await messaging.sendEachForMulticast({
      tokens: tokens.slice(i, i + FCM_BATCH),
      notification: {title, body},
      data: {type: "broadcast"},
    });
    delivered += response.successCount;
    failed += response.failureCount;
  }
  return {users: users.length, delivered, failed};
}
