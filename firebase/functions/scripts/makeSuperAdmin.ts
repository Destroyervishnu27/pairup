// Makes an existing account the first superAdmin. Run once per project.
//
// The account must already exist (create it in Firebase console → Authentication
// → Add user, with email and password). Then, from firebase/functions:
//
//   npx tsx scripts/makeSuperAdmin.ts <email> <projectId>
//
// It uses Application Default Credentials: either run
// `gcloud auth application-default login` first, or set
// GOOGLE_APPLICATION_CREDENTIALS to a service-account key file (never commit it).
import {applicationDefault, initializeApp} from "firebase-admin/app";
import {getAuth} from "firebase-admin/auth";

async function main(): Promise<void> {
  const [email, projectId] = process.argv.slice(2);
  if (!email || !projectId) {
    console.error("Usage: npx tsx scripts/makeSuperAdmin.ts <email> <projectId>");
    process.exit(1);
  }

  initializeApp({credential: applicationDefault(), projectId});
  const auth = getAuth();

  const user = await auth.getUserByEmail(email);
  await auth.setCustomUserClaims(user.uid, {...(user.customClaims ?? {}), role: "superAdmin"});
  // Forces a fresh token so the role applies on the next sign-in.
  await auth.revokeRefreshTokens(user.uid);

  console.log(`Done: the account is now a superAdmin in ${projectId}. Sign in again to use it.`);
}

main().catch((error: unknown) => {
  console.error("Failed:", error instanceof Error ? error.message : error);
  process.exit(1);
});
