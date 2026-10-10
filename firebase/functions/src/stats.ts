import {Timestamp} from "firebase-admin/firestore";
import type {Firestore} from "firebase-admin/firestore";
import {MATCHES, REPORTS, STATS, USERS} from "./paths";

/** PairUp's day runs on India time. */
const IST_OFFSET_MS = 5.5 * 60 * 60 * 1000;
const DAY_MS = 24 * 60 * 60 * 1000;

/** The IST calendar day containing `instant`, as `YYYY-MM-DD`. */
export function istDay(instant: Date): string {
  return new Date(instant.getTime() + IST_OFFSET_MS).toISOString().slice(0, 10);
}

/** Start (inclusive) and end (exclusive) of an IST calendar day. */
export function istDayBounds(day: string): {start: Date; end: Date} {
  const start = new Date(Date.parse(`${day}T00:00:00.000Z`) - IST_OFFSET_MS);
  return {start, end: new Date(start.getTime() + DAY_MS)};
}

async function countBetween(
  db: Firestore,
  collection: string,
  field: string,
  start: Date,
  end: Date,
): Promise<number> {
  const snapshot = await db
    .collection(collection)
    .where(field, ">=", Timestamp.fromDate(start))
    .where(field, "<", Timestamp.fromDate(end))
    .count()
    .get();
  return snapshot.data().count;
}

/** Counts one day's sign-ups, active users, matches and reports, and stores them. */
export async function aggregateDay(db: Firestore, day: string): Promise<void> {
  const {start, end} = istDayBounds(day);
  const [signups, activeUsers, matches, reports] = await Promise.all([
    countBetween(db, USERS, "createdAt", start, end),
    countBetween(db, USERS, "lastActive", start, end),
    countBetween(db, MATCHES, "createdAt", start, end),
    countBetween(db, REPORTS, "createdAt", start, end),
  ]);
  await db.doc(`${STATS}/daily_${day}`).set({signups, activeUsers, matches, reports});
}

/**
 * Refreshes today's running totals and settles yesterday's, so the dashboard
 * is current during the day and exact once the day is over.
 */
export async function aggregateDailyStats(db: Firestore, now: Date = new Date()): Promise<void> {
  const today = istDay(now);
  const yesterday = istDay(new Date(now.getTime() - DAY_MS));
  await Promise.all([aggregateDay(db, today), aggregateDay(db, yesterday)]);
}
