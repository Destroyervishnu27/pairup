# PairUp — Build Tasks for Claude Code

Work top to bottom. One task per session/step. Tick `[x]` when done, analyze clean, and committed.
Spec: `docs/PairUp-Requirements.md`. Rules: `CLAUDE.md`.
Tasks marked **(YOU)** need Vishnu to do something outside VS Code — Claude Code should give exact steps and wait.

---

## Phase 0 — Repository setup (Week 1)

- [x] **0.1 Check tools.** Run `flutter --version`, `flutter doctor`, `dart --version`, `node -v` (need 20+), `firebase --version`, `flutterfire --version`, `git --version`. Report anything missing with install commands for my OS.
- [x] **0.2 Git init.** `git init`, create `.gitignore` (Flutter + Node + secrets list from CLAUDE.md), `README.md` (short project intro + how to run each app), initial commit on `main`, create `develop` branch and switch to it.
- [x] **0.3 Shared package.** Create `shared/pairup_shared` with `flutter create --template=package`. Set up folders `lib/src/{models,services,providers,theme,widgets,admin,utils}` and barrel file `lib/pairup_shared.dart`. Add dependencies listed in CLAUDE.md (firebase, riverpod, freezed, json, google_fonts, cached_network_image) and dev deps (build_runner, freezed, json_serializable, riverpod_generator, flutter_lints).
- [x] **0.4 User app.** In `Pair Up App/` run `flutter create --org com.infinityworld --project-name pairup_app --platforms android,ios .`. Add path dependency to `pairup_shared`, go_router, flutter_riverpod. Set Android `minSdk 24`, iOS deployment target 15.0 (required by the Firebase iOS SDK). App display name "PairUp".
- [ ] **0.5 Admin mobile app.** In `Admin App/Mobile app/` run `flutter create --org com.infinityworld --project-name pairup_admin_mobile --platforms android,ios .`. Change Android applicationId and iOS bundle id to `com.infinityworld.pairup.admin`. Display name "PairUp Admin". Add shared package path dependency.
- [ ] **0.6 Admin web app.** In `Admin App/Web/` run `flutter create --org com.infinityworld --project-name pairup_admin_web --platforms web .`. Title "PairUp Admin", set `web/manifest.json` theme_color `#FF3D6E`, background `#FFF7FA`. Add shared package path dependency, fl_chart, data_table_2.
- [ ] **0.7 Firebase folder.** Create `firebase/firestore.rules`, `firebase/storage.rules`, `firebase/firestore.indexes.json` (start with deny-all rules + TODO), and `firebase/functions` (TypeScript, Node 20, eslint) with an empty `index.ts`. Create root `firebase.json` (rules, indexes, functions source `firebase/functions`, hosting public `Admin App/Web/build/web` with SPA rewrite, emulators for auth/firestore/storage/functions) and `.firebaserc` with aliases `dev: pairup-dev`, `prod: pairup-prod`.
- [ ] **0.8 VS Code setup.** Create `.vscode/launch.json` with configs: "PairUp App", "Admin Mobile", "Admin Web (Chrome)" (each with correct `cwd`), `.vscode/settings.json` (format on save, dart line length 100, exclude build folders) and `.vscode/extensions.json` (Dart, Flutter, Firebase, ESLint, Error Lens).
- [ ] **0.9 CI.** `.github/workflows/ci.yml`: on pull_request and push to develop/main → set up Flutter stable, run `flutter pub get`, `dart run build_runner build`, `flutter analyze`, `flutter test` for shared + 3 apps (quote paths), and `npm ci && npm run build && npm run lint` in `firebase/functions`.
- [ ] **0.10 (YOU) GitHub remote.** Give me steps to create private repo `pairup` on GitHub and push `main` + `develop` (`git remote add origin ...`, `git push -u origin main develop`). Then remind me to protect `main`.
- [ ] **0.11 (YOU) Firebase projects.** Give me exact steps: create `pairup-dev` and `pairup-prod` in Firebase console (Blaze plan for Functions), enable Auth providers (Phone, Google, Apple, Email/Password for admins), Firestore (region `asia-south1`), Storage, then run `flutterfire configure` in each of the 3 app folders with output `lib/firebase_options_dev.dart` / `lib/firebase_options_prod.dart`. Wait for me to confirm.
- [ ] **0.12 Flavors / environments.** Add `lib/app/env.dart` with `Env.dev` / `Env.prod` using `--dart-define=ENV=dev|prod`, initialise Firebase with the matching options file in each app's `main.dart`. Update `.vscode/launch.json` with dev and prod configs.

## Phase 1 — Design system (Week 2)

- [ ] **1.1 Colors + theme.** In shared: `PairUpColors` (all tokens from CLAUDE.md + `brandGradient`), `PairUpTheme.light()` (Material 3, Poppins via google_fonts, button/card/input/chip/bottom-nav/app-bar themes), `PairUpTextStyles`. Add a small golden/widget test that the theme builds.
- [ ] **1.2 Shared widgets.** `PairUpLogo` (CustomPainter: rounded-square gradient + two white hearts, right one raised; optional wordmark "Pair" ink + "Up" gradient text), `PairUpGradientButton`, `PairUpOutlineButton`, `GradientBackground`, `PairUpAvatar` (initial fallback), `PairUpChip`, `LoadingView`, `ErrorView`, `EmptyView`.
- [ ] **1.3 App icons + splash.** Export the logo to `docs/assets/app_icon_1024.png` (render from `PairUpLogo` or the HTML source), add flutter_launcher_icons and flutter_native_splash (background `#FF3D6E` → use solid pink on native splash) to the user app and admin mobile app. (Ask before adding these two dev packages.)
- [ ] **1.4 Theme everywhere.** Each app's `MaterialApp.router` uses `PairUpTheme.light()`. Create a temporary "Design preview" screen in the user app that shows logo, buttons, chips, colors — compare with `docs/assets/pairup-app-screens.png`.

## Phase 2 — Models & services (Week 2)

- [ ] **2.1 Models (freezed).** `AppUser`, `PrivateProfile`, `Swipe` (+ `SwipeDirection` enum), `Match`, `Message`, `Report` (+ `ReportStatus`, `ReportReason`), `Block`, `AdminSettings`, `DailyStats`, with `fromJson/toJson` and `TimestampConverter`, `GeoPointConverter`. Add `matchIdFor(uidA, uidB)` util (sorted + `_`).
- [ ] **2.2 Repositories.** `AuthRepository` (phone verify/confirm, Google, Apple, email for admin, signOut, authStateChanges, id-token role claim), `UserRepository`, `SwipeRepository`, `MatchRepository`, `ChatRepository`, `ReportRepository`, `BlockRepository`, `StorageRepository` (compress + upload photo), `AdminRepository`. Expose Riverpod providers for each.
- [ ] **2.3 Unit tests** for model JSON round-trips and `matchIdFor` using `fake_cloud_firestore` (ask before adding).

## Phase 3 — Auth & onboarding (Weeks 3–4)

- [ ] **3.1 Router.** go_router with routes for splash, login, otp, onboarding, location, home shell (Discover / Matches / Profile tabs), profile detail, match, chat, settings. Redirect logic: not signed in → login; signed in but `profileComplete == false` → onboarding; banned → sign out + message.
- [ ] **3.2 Splash + Welcome/Login screen** exactly like mockup 1 (gradient top, logo, white bottom sheet, 3 buttons, 18+ terms text).
- [ ] **3.3 Phone OTP flow**: phone input with +91 default, OTP screen (6 boxes, 30 s resend timer, auto-read on Android), error handling.
- [ ] **3.4 Google + Apple sign-in** (Apple button only shown on iOS).
- [ ] **3.5 Onboarding steps 1–5** (name + DOB with 18+ block, gender + interested in, photos 2–6 with crop/compress/upload and reorder, bio + 3–5 interests, location permission). Writes public profile + `private/data`, sets `profileComplete`.
- [ ] **3.6 (YOU) Android SHA-1/SHA-256 + iOS APNs/URL schemes.** Give me commands (`./gradlew signingReport`) and console steps; update `Info.plist` URL scheme for Google sign-in.
- [ ] **3.7 Firestore + Storage rules for users/private/photos** + emulator rules tests (`@firebase/rules-unit-testing` in `firebase/functions/test` or `firebase/tests`).

## Phase 4 — Discover & swipe (Weeks 5–6)

- [ ] **4.1 Location service**: get position, compute geohash, save to user doc (`geohash`, `geopoint`) and exact location in private.
- [ ] **4.2 Discovery provider**: geohash query per requirements §10, client filters (age, distance, mutual gender interest), exclude swiped/matched/blocked, batches of 20, prefetch at 5 left.
- [ ] **4.3 Discover screen** like mockup 2: top bar with logo, card stack with photo bars + tap to change photo, name/age/verified badge/job/distance/chips, pass/super-like/like buttons, swipe gestures, "Out of people nearby" empty state.
- [ ] **4.4 Profile detail screen** with photo carousel, bio, interests, distance, report/block menu.
- [ ] **4.5 Discovery settings screen** (distance slider 2–100 km, age range 18–60, show me).
- [ ] **4.6 Swipe writes** to `users/{uid}/swipes/{target}`; show "daily limit reached" when the Function rejects.

## Phase 5 — Matching (Week 7)

- [ ] **5.1 Function `onSwipeCreated`**: enforce daily like limit, if like/superlike and reverse like exists → create `matches/{id}` in a transaction (idempotent), send FCM to both; superlike → push to target.
- [ ] **5.2 "It's a Match" screen** like mockup 3 (listen for new matches created while user is swiping).
- [ ] **5.3 Matches list screen** like mockup 5 (new matches row, conversations sorted by `lastMessageAt`, unread badge).
- [ ] **5.4 Rules + tests** for swipes and matches (clients cannot write matches).

## Phase 6 — Chat & push (Weeks 8–9)

- [ ] **6.1 Chat screen** like mockup 4: paginated stream (30), gradient sent bubbles, white received bubbles, date separators, "Seen" receipts, typing indicator, send button.
- [ ] **6.2 Function `onMessageCreated`**: update lastMessage/lastMessageAt/unread, push to receiver (skip if muted/blocked).
- [ ] **6.3 FCM in app**: request permission, save/remove tokens, foreground notifications via flutter_local_notifications, tap → open chat/match.
- [ ] **6.4 Unmatch** (Function or rules-safe update) and hide chat for both.
- [ ] **6.5 Rules + tests** for messages.

## Phase 7 — Safety & account (Week 10)

- [ ] **7.1 Block + report** UI on profile detail and chat; report reasons list; block hides both ways.
- [ ] **7.2 Function `onPhotoUploaded`**: Cloud Vision SafeSearch; flagged → move to review list + hide.
- [ ] **7.3 Functions `banUser` / `deleteAccount`**: disable/delete Auth user, delete Firestore docs + Storage photos.
- [ ] **7.4 My profile + Edit profile + Account settings** screens like mockup 6 (completion ring, photo grid, interests, pause, logout, delete account with confirm).

## Phase 8 — Admin core (Weeks 11–12)

- [ ] **8.1 Function `setAdminRole`** (callable, superAdmin only) + script `firebase/functions/scripts/makeSuperAdmin.ts` to set the first superAdmin by email.
- [ ] **8.2 Shared admin screens** in `pairup_shared/lib/src/admin/`: admin login (email/password + role check), dashboard (KPI cards + sign-ups chart), users list/search/detail with suspend/ban/delete, reports queue with filters (Open / In review / Closed) and Ban/Warn/Dismiss actions.
- [ ] **8.3 Admin Web shell**: ink sidebar with gradient active item, top bar, responsive layout (match `docs/assets/pairup-admin-screens.png`).
- [ ] **8.4 Admin Mobile shell**: bottom tabs Home / Users / Reports / More.
- [ ] **8.5 Scheduled Function `aggregateDailyStats`** writing `stats/daily_YYYY-MM-DD`.
- [ ] **8.6 Admin rules + tests** (only role claims can read reports/admin data).

## Phase 9 — Admin extras (Week 13)

- [ ] **9.1 Verifications + Photo review** screens (web + mobile).
- [ ] **9.2 Notifications** (web): send push to all or segment via callable Function `broadcastPush`.
- [ ] **9.3 Settings** (web): edit `adminSettings/app` (daily like limit, min age, banned words, min app version).
- [ ] **9.4 Admin users** (web, superAdmin): list admins, assign roles.

## Phase 10 — Polish, testing, release (Weeks 14–16)

- [ ] **10.1 Polish**: animations (swipe, match), empty/error states, haptics, app version gate using `minAppVersion`.
- [ ] **10.2 Crashlytics + Analytics** events: sign_up, profile_complete, swipe, match, message_sent.
- [ ] **10.3 App Check** in all apps (Play Integrity, App Attest, reCAPTCHA Enterprise for web).
- [ ] **10.4 Tests**: widget tests for login/discover/chat, integration test of sign-in → swipe → match on emulators, rules tests green.
- [ ] **10.5 (YOU) Release**: steps for Android keystore + `key.properties`, Play internal testing, App Store Connect + TestFlight, privacy policy URL, data safety form, demo account.
- [ ] **10.6 Deploy**: `firebase deploy` to prod (rules, indexes, functions), build and deploy admin web to Hosting site `pairup-admin`, tag `v1.0.0` on `main`.
