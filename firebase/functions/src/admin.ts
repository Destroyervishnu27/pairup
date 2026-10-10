import type {Auth} from "firebase-admin/auth";
import type {Firestore} from "firebase-admin/firestore";
import {HttpsError} from "firebase-functions/v2/https";
import {USERS} from "./paths";

export const ADMIN_ROLES = ["superAdmin", "moderator", "viewer"] as const;
export type AdminRole = (typeof ADMIN_ROLES)[number];

/** The caller of a callable Function, as far as authorisation is concerned. */
export interface Caller {
  uid: string;
  role?: unknown;
}

export function isAdminRole(value: unknown): value is AdminRole {
  return typeof value === "string" && (ADMIN_ROLES as readonly string[]).includes(value);
}

/** Throws unless the caller is signed in. */
export function requireAuth(caller: Caller | undefined): Caller {
  if (!caller) throw new HttpsError("unauthenticated", "Sign in first.");
  return caller;
}

/** Throws unless the caller holds one of `roles`. */
export function requireRole(caller: Caller | undefined, roles: readonly AdminRole[]): Caller {
  const signedIn = requireAuth(caller);
  if (!isAdminRole(signedIn.role) || !roles.includes(signedIn.role)) {
    throw new HttpsError("permission-denied", "You do not have permission to do this.");
  }
  return signedIn;
}

export function requireString(value: unknown, name: string): string {
  if (typeof value !== "string" || value.trim() === "") {
    throw new HttpsError("invalid-argument", `${name} is required.`);
  }
  return value.trim();
}

/**
 * Gives the account with `email` an admin role, or removes it when `role` is
 * null. Only a superAdmin may call this, and they cannot demote themselves,
 * so the project can never be left without a superAdmin by accident.
 */
export async function setAdminRole(
  auth: Auth,
  caller: Caller | undefined,
  data: {email?: unknown; role?: unknown},
): Promise<{uid: string; role: AdminRole | null}> {
  const admin = requireRole(caller, ["superAdmin"]);
  const email = requireString(data.email, "email");
  const role = data.role ?? null;
  if (role !== null && !isAdminRole(role)) {
    throw new HttpsError("invalid-argument", "role must be superAdmin, moderator, viewer or null.");
  }

  let user;
  try {
    user = await auth.getUserByEmail(email);
  } catch {
    throw new HttpsError("not-found", "No account exists with that email.");
  }
  if (user.uid === admin.uid && role !== "superAdmin") {
    throw new HttpsError("failed-precondition", "You cannot remove your own superAdmin role.");
  }

  const claims = {...(user.customClaims ?? {})};
  if (role === null) {
    delete claims.role;
  } else {
    claims.role = role;
  }
  await auth.setCustomUserClaims(user.uid, claims);
  // The new role applies the next time the account's token refreshes.
  await auth.revokeRefreshTokens(user.uid);
  return {uid: user.uid, role};
}

export interface AdminAccount {
  uid: string;
  email: string | null;
  role: AdminRole;
  disabled: boolean;
}

/** Lists every account with an admin role. SuperAdmin only. */
export async function listAdmins(auth: Auth, caller: Caller | undefined): Promise<AdminAccount[]> {
  requireRole(caller, ["superAdmin"]);

  const admins: AdminAccount[] = [];
  let pageToken: string | undefined;
  do {
    const page = await auth.listUsers(1000, pageToken);
    for (const user of page.users) {
      const role = user.customClaims?.role;
      if (isAdminRole(role)) {
        admins.push({uid: user.uid, email: user.email ?? null, role, disabled: user.disabled});
      }
    }
    pageToken = page.pageToken;
  } while (pageToken);

  return admins.sort((a, b) => (a.email ?? "").localeCompare(b.email ?? ""));
}

/**
 * Bans or unbans a user: sets `isBanned` on the profile and disables the Auth
 * account. Banning also signs the user out everywhere.
 */
export async function banUser(
  db: Firestore,
  auth: Auth,
  caller: Caller | undefined,
  data: {uid?: unknown; banned?: unknown},
): Promise<{uid: string; banned: boolean}> {
  const moderator = requireRole(caller, ["superAdmin", "moderator"]);
  const uid = requireString(data.uid, "uid");
  const banned = data.banned !== false;
  if (uid === moderator.uid) {
    throw new HttpsError("failed-precondition", "You cannot ban yourself.");
  }

  try {
    await auth.updateUser(uid, {disabled: banned});
  } catch {
    throw new HttpsError("not-found", "That user does not exist.");
  }
  if (banned) await auth.revokeRefreshTokens(uid);

  // A banned profile is also hidden from Discover.
  await db
    .doc(`${USERS}/${uid}`)
    .set(banned ? {isBanned: true, isActive: false} : {isBanned: false, isActive: true}, {
      merge: true,
    });
  return {uid, banned};
}
