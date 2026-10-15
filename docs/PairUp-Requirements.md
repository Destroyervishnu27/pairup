# PairUp — Dating App — Requirements & Development Plan

Flutter + Firebase · Android, iOS and Admin Web · Owner: Vishnu

## 1. Overview

One Flutter codebase ships PairUp to Android and iOS, with Firebase handling login, database, media, push and server logic. Users build a profile, swipe on nearby people, and chat once both sides like each other. A separate Admin app (Flutter mobile + Flutter web) is used for moderation.

| Item | Decision |
| --- | --- |
| App name | PairUp |
| Platforms | Android 7.0+ (API 24), iOS 15+, Admin on Web |
| Framework | Flutter (Dart 3) |
| Backend | Firebase (Auth, Firestore, Storage, Cloud Functions, FCM, Hosting) |
| Target users | Adults 18+, starting with Indian metro cities |
| Core loop | Profile → Discover → Swipe → Match → Chat |

Minimum age is 18, enforced at signup and in store listings (dating apps are rated 17+ on the App Store and Mature on Play).

## 2. Brand identity

PairUp uses a pink-to-violet gradient: two hearts, the right one raised, read as "a pair" that goes "up". The same palette is used in the user app, admin mobile and admin web.

![PairUp logo](assets/pairup-logo.png)

Logo source (HTML/SVG, re-render or export to app icon): `assets/pairup-logo-source.html`

### Color palette

| Token | Hex | Used for |
| --- | --- | --- |
| primary (Pair Pink) | #FF3D6E | Like button, active tab, links, badges |
| secondary (Up Violet) | #7B3FE4 | Gradient end, read receipts, admin accents |
| brandGradient | #FF3D6E → #7B3FE4 (135°, topLeft → bottomRight) | Logo, primary buttons, sent chat bubbles, splash |
| ink | #1E1B2E | Headings, body text, admin sidebar, match screen |
| muted | #6E6A7C | Secondary text, inactive icons |
| background | #FFF7FA | Screen background |
| surface | #FFFFFF | Cards, sheets, nav bar |
| line | #F1E6EC | Borders, dividers |
| tint | #FFE4EC | Chips, soft badges |
| superLike (gold) | #FFB020 | Super like star, warnings |
| success | #22C55E | Online dot, positive stats |
| error | #E5484D | Ban, errors, open reports |

**Typography:** Poppins (google_fonts) — Bold for headings and logo wordmark, Medium (w500/w600) for buttons, Regular for body.
**Shape:** buttons radius 24 (pill, height 48), cards radius 16–22, chips radius 12–14.

**In code:** define these once as `PairUpColors` and `PairUpTheme` (ThemeData + ColorScheme) inside `shared/pairup_shared`, so all three apps import the same theme and never hard-code a hex value.

## 3. Core features

The MVP covers login, profiles, swiping, matching, chat and the admin panel.

| Feature | What it does | Phase |
| --- | --- | --- |
| Sign up / login | Phone OTP, Google, Apple sign-in | MVP |
| Onboarding | Name, DOB (18+ check), gender, interested in, bio, interests | MVP |
| Photos | 2–6 photos, reorder, set primary | MVP |
| Discovery | Card stack filtered by distance, age range, gender preference | MVP |
| Swipe | Like, Pass and Super like buttons under the card (dragging the card is turned off) | MVP |
| Match | Mutual like creates a match and a chat room | MVP |
| Chat | Real-time 1:1 text, read receipts, typing indicator | MVP |
| Push notifications | New match, new message | MVP |
| Block / report / unmatch | Hides both users from each other, sends report to admin | MVP |
| Settings | Edit profile, filters, pause account, delete account | MVP |
| Admin panel | Review reports, ban users, view stats — Flutter mobile app + Flutter web | MVP |
| Photo verification | Selfie pose check, verified badge | Phase 2 |
| Image messages / GIFs | Media in chat | Phase 2 |
| Premium | Unlimited likes, rewind, see who liked you, boost | Phase 2 |
| Voice / video call | In-app calls via Agora or WebRTC | Phase 3 |

## 4. Admin panel

The admin panel is built twice from shared code: an Android/iOS app for moderating on the go and a web panel for daily operations. Both use the shared package and the PairUp theme.

| Module | What admins can do | Web | Mobile |
| --- | --- | --- | --- |
| Login | Email + password (Firebase Auth), admin-only via custom claim | Yes | Yes |
| Dashboard | Total users, daily active, new matches, sign-ups chart, open reports | Yes | Yes (summary) |
| Users | Search, view profile and photos, suspend, ban, delete, reset verification | Yes | Yes |
| Reports | Queue by status, see chat context, ban / warn / dismiss | Yes | Yes |
| Verifications | Approve or reject selfie verification | Yes | Yes |
| Photo review | Approve or remove photos flagged by SafeSearch | Yes | Yes |
| Matches | Look up a match, deactivate it | Yes | No |
| Notifications | Send push to all users or a segment (city, age, gender) | Yes | No |
| Settings | Daily like limit, min age, banned words, app version gate | Yes | No |
| Admin users | Add admins and assign roles | Yes | No |

**Roles (Firebase custom claims `role`):**

- `superAdmin` — everything, including admin users and settings.
- `moderator` — users, reports, verifications, photo review.
- `viewer` — dashboard and read-only lists.

Custom claims are set from a Cloud Function (`setAdminRole`) that only a superAdmin can call. Firestore rules check `request.auth.token.role` for every admin read or write. The first superAdmin is set with a one-off script (`firebase/functions/scripts/makeSuperAdmin.ts`).

**Web hosting:** deploy the admin web build to Firebase Hosting as a separate site (e.g. `admin.pairup.app`), with App Check and the admin custom-claim check on login.

## 5. Tech stack

| Layer | Tool | Used for |
| --- | --- | --- |
| UI | Flutter (stable, Dart 3) | Android + iOS + Web |
| State management | Riverpod (flutter_riverpod + riverpod_annotation) | App state, Firestore streams |
| Navigation | go_router | Routes, auth redirects |
| Models | freezed + json_serializable | Immutable models, JSON |
| Auth | Firebase Authentication | Phone OTP, Google, Apple, admin email |
| Database | Cloud Firestore | Users, swipes, matches, messages, reports |
| Media | Firebase Storage | Profile and chat photos |
| Server logic | Cloud Functions v2 (Node 22, TypeScript) | Match creation, notifications, moderation, admin roles |
| Push | Firebase Cloud Messaging | Match and message alerts |
| Location | geolocator + geoflutterfire_plus | Current location, geohash queries |
| Security | Firebase App Check | Blocks non-app traffic |
| Monitoring | Crashlytics, Analytics | Crashes, funnels, retention |
| Moderation | Cloud Vision SafeSearch (via Function) | Flag explicit photos |
| Payments (phase 2) | RevenueCat | Subscriptions on both stores |

**Key Flutter packages:** firebase_core, firebase_auth, cloud_firestore, firebase_storage, firebase_messaging, firebase_app_check, firebase_crashlytics, google_sign_in, sign_in_with_apple, flutter_riverpod, go_router, freezed_annotation, json_annotation, google_fonts, flutter_card_swiper, image_picker, image_cropper, cached_network_image, flutter_local_notifications, geolocator, geoflutterfire_plus, intl. Admin web also: fl_chart, data_table_2.

## 6. Architecture

The apps talk to Firebase directly for reads and simple writes; anything that affects another user goes through a Cloud Function trigger.

```mermaid
flowchart LR
  App[PairUp app<br/>Android + iOS] --> Auth[Firebase Auth]
  Admin[Admin app<br/>Mobile + Web] --> Auth
  App --> FS[(Firestore)]
  Admin --> FS
  App --> ST[(Storage)]
  FS -- swipe written --> CF[Cloud Functions]
  CF -- creates match --> FS
  CF --> FCM[Cloud Messaging]
  FCM -- push --> App
  ST -- new photo --> CF
```

**`lib/` layout inside each Flutter app (feature-first):**

```
lib/
  main.dart
  app/            # router, app widget, flavor config
  features/
    auth/         # login, OTP, social sign-in
    onboarding/   # profile setup steps
    discover/     # card stack, filters
    matches/      # match list
    chat/         # chat screen, message input
    profile/      # view/edit profile, photos
    settings/     # preferences, account
  widgets/        # app-only UI
```

Each feature folder holds `presentation/` (screens, widgets), `application/` (Riverpod providers/controllers) and uses repositories from `pairup_shared`.

Firebase environments: `pairup-dev` and `pairup-prod` (add staging later), configured with FlutterFire CLI.

## 7. Project structure and GitHub

All code lives in one GitHub repository (monorepo).

```
PairUp/
├── CLAUDE.md                Instructions for Claude Code
├── docs/                    Requirements doc + this Development Plan
├── firebase/                Shared Firestore/Storage security rules
│   ├── firestore.rules
│   ├── storage.rules
│   ├── firestore.indexes.json
│   └── functions/           Cloud Functions (TypeScript)
├── shared/
│   └── pairup_shared/       Shared Dart package: models, Firebase services, theme
│       └── lib/
│           ├── pairup_shared.dart   (barrel export)
│           └── src/
│               ├── models/      AppUser, Swipe, Match, Message, Report, Block
│               ├── services/    auth, firestore repositories, storage, fcm, location
│               ├── theme/       PairUpColors, PairUpTheme, text styles
│               └── widgets/     PairUpButton, GradientBackground, Avatar, PairUpLogo, ProfileCard
├── Admin App/
│   ├── Mobile app/          Flutter app — Android + iOS (Admin)
│   └── Web/                 Flutter web build of the Admin panel
├── Pair Up App/             Flutter app — Android + iOS
├── firebase.json
├── .firebaserc
├── .github/workflows/ci.yml
├── .vscode/                 launch.json, settings.json, extensions.json
├── .gitignore
└── README.md
```

**Rules for the structure:**

- Folder names with spaces are kept, but each `pubspec.yaml` sets `name:` explicitly: `pairup_app`, `pairup_admin_mobile`, `pairup_admin_web`. Always quote these paths in shell commands.
- Every app depends on the shared package by path: `pairup_shared: { path: ../shared/pairup_shared }` (from `Pair Up App`) or `../../shared/pairup_shared` (from inside `Admin App/*`).
- Admin screens that are identical on mobile and web live in `pairup_shared/lib/src/admin/` so both admin apps reuse them; each admin app only adds its own shell (bottom tabs on mobile, sidebar on web).
- Bundle IDs / application IDs: `com.infinityworld.pairup`, `com.infinityworld.pairup.admin`.

**GitHub workflow:**

| Item | Rule |
| --- | --- |
| Repository | Private repo `pairup` on GitHub |
| Branches | `main` (production), `develop` (integration), `feature/<name>`, `fix/<name>`, `release/<version>` |
| Merging | Pull request into `develop`, CI must pass; `develop` → `main` only for releases |
| Commit messages | Conventional commits: `feat(app): swipe card stack`, `fix(admin-web): report filter`, `chore(shared): bump firebase` |
| Scopes | `app`, `admin-mobile`, `admin-web`, `shared`, `firebase`, `docs` |
| Tags | `v1.0.0` style on `main` for each store release |
| Secrets | Never commit `google-services.json`, `GoogleService-Info.plist`, `firebase_options*.dart`, keystores, `key.properties` or `.env` |

**CI with GitHub Actions:** on every PR run `flutter analyze` and `flutter test` for the shared package and all three apps, and `npm run build` + lint for functions.

## 8. Authentication flow

Phone OTP is the primary login; Google and Apple are offered alongside it (Apple sign-in is mandatory on iOS when other social logins exist).

```mermaid
flowchart TD
  A[Splash] --> B{Signed in?}
  B -- No --> C[Login screen]
  C --> D[Phone OTP / Google / Apple]
  D --> E{Profile complete?}
  B -- Yes --> E
  E -- No --> F[Onboarding steps]
  F --> G[Location permission]
  G --> H[Discover]
  E -- Yes --> H
```

The go_router redirect checks `authStateChanges()` and the user's `profileComplete` flag on every launch. Banned users (`isBanned`) are signed out with a message.

**Onboarding steps:**

1. Name and date of birth — block signup if under 18.
2. Gender and who they want to see.
3. Upload 2–6 photos (cropped, compressed to ~1080px, JPEG quality 80 before upload).
4. Bio (max 500 characters) and 3–5 interests.
5. Location permission, then set `profileComplete: true`.

**Firebase setup notes:** add SHA-1 and SHA-256 fingerprints for Android phone auth and Google sign-in; upload an APNs key for iOS phone auth and push; enable App Check (Play Integrity / App Attest; reCAPTCHA Enterprise for admin web).

## 9. Firestore data model

| Collection | Doc ID | Key fields |
| --- | --- | --- |
| `users` | uid | name, age, gender, interestedIn[], bio, interests[], photos[], job?, city?, geohash, geopoint, ageRange {min,max}, maxDistanceKm, profileComplete, isActive, isVerified, isBanned, lastActive, createdAt |
| `users/{uid}/private/data` | `data` | phone, dob, exactLocation, fcmTokens[], notificationsMuted, likesToday, likesResetAt |
| `users/{uid}/swipes` | targetUid | direction (like / pass / superlike), createdAt |
| `matches` | uidA_uidB (sorted) | users[2], createdAt, lastMessage, lastMessageAt, unread {uid: count}, isActive, typing {uid: timestamp}, clearedAt {uid: timestamp} (chat deleted for that user) |
| `matches/{id}/messages` | auto | senderId, text, imageUrl?, createdAt, readBy[], deletedFor[] (hidden for those uids), deletedForEveryone (sender removed it; text cleared) |
| `reports` | auto | reporterId, reportedId, reason, details, matchId?, status (open / inReview / closed), action, handledBy, createdAt |
| `blocks` | blockerUid_blockedUid | blockerId, blockedId, createdAt |
| `adminSettings` | `app` | dailyLikeLimit, minAge, bannedWords[], minAppVersion |
| `stats` | `daily_YYYY-MM-DD` | signups, activeUsers, matches, reports (written by a scheduled Function) |
| `photoReviews` | auto | uid, storagePath, photoUrl, adult, violence, racy, status (pending / approved / removed), handledBy, createdAt (written by `onPhotoUploaded`) |
| `verifications` | uid | selfieUrl, status (pending / approved / rejected), handledBy, createdAt |

**Design rules:**

- Store `age` and `geohash` on the user doc so discovery queries don't compute them.
- Match ID = the two uids sorted and joined with `_`, so a duplicate match can never exist.
- Keep `lastMessage` on the match doc so the match list needs one query.
- Sensitive fields (phone, DOB, exact location, FCM tokens) live only in `private/data`.

**Composite indexes:** users: gender + isActive + geohash; matches: users (array-contains) + lastMessageAt desc; reports: status + createdAt desc.

## 10. Swipe, matching and discovery

The client only writes swipes; a Cloud Function decides whether a match exists.

```mermaid
sequenceDiagram
  participant A as User A app
  participant DB as Firestore
  participant F as Cloud Function
  participant B as User B app
  A->>DB: write users/A/swipes/B = like
  DB->>F: onSwipeCreated trigger
  F->>DB: read users/B/swipes/A
  alt B already liked A
    F->>DB: create matches/A_B
    F->>B: FCM "New match"
    F->>A: FCM "New match"
  end
```

**Discovery query:**

1. Get the user's location and compute geohash bounds for `maxDistanceKm` (geoflutterfire_plus).
2. Query `users` where gender is in the user's `interestedIn`, `isActive == true`, inside the geohash bounds.
3. Filter on the client: age range, exact distance, and the other user's `interestedIn` includes this user's gender.
4. Remove anyone already swiped, matched or blocked.
5. Load 20 cards at a time; fetch the next batch when 5 remain.

**Limits:** free users get 50 likes per 24 hours (`adminSettings.app.dailyLikeLimit`), enforced in the swipe Function.

## 11. Chat and notifications

- Stream the latest 30 messages ordered by `createdAt` desc; paginate older ones on scroll.
- A Function (`onMessageCreated`) updates `lastMessage`, `lastMessageAt`, the other user's `unread` count and sends the push.
- Read receipts: add the reader's uid to `readBy` when the chat is open; reset own `unread` count.
- Typing indicator: `typing.{uid}` timestamp on the match doc, treated as typing if under 5 seconds old.
- Unmatch sets `isActive: false` and hides the chat for both users.

| Event | Trigger | Push message |
| --- | --- | --- |
| New match | match created in `onSwipeCreated` | "You have a new match!" |
| New message | `onMessageCreated` | Sender name + first 50 chars |
| Super like received | `onSwipeCreated` (superlike) | "Someone super liked you" |

Save each device's FCM token in `private/data.fcmTokens` on login, remove on logout, and delete tokens FCM reports as unregistered.

## 12. Security, safety and privacy

- Firestore rules: users read public profiles only when signed in; users write only their own doc and never protected fields (`isVerified`, `isBanned`, `age` must match DOB via Function); swipes writable only by owner; matches and match writes are Functions-only; messages readable/writable only by the two match users; reports create-only; admin collections readable only with `request.auth.token.role` in the admin roles.
- Storage rules: `users/{uid}/photos/*` writable only by owner, images only, max 5 MB.
- Never show exact location — display rounded distance ("3 km away").
- Block and report on every profile and chat; a blocked user disappears on both sides.
- Auto-scan uploaded photos with Cloud Vision SafeSearch (`onPhotoUploaded`); hold flagged ones for review.
- Ban flow: set `isBanned`, disable the Auth account from a Function.
- In-app account deletion removes Auth user, Firestore docs and Storage photos (required by both stores).
- Follow India's Digital Personal Data Protection Act, 2023: consent at signup, purpose-limited use, deletion on request.

## 13. Screens

### PairUp app (14 screens, bottom nav: Discover, Matches, Profile)

| # | Screen | Main elements | Design rules |
| --- | --- | --- | --- |
| 1 | Splash | Logo on gradient, auth check | Full brandGradient |
| 2 | Welcome / Login | Phone, Google, Apple buttons, terms link | Gradient top with white logo, white bottom sheet (radius 28) |
| 3 | OTP verify | 6-digit input, resend timer (30 s) | Pink focused border |
| 4 | Onboarding (multi-step) | Name, DOB, gender, preference, photos, bio, interests | Progress bar in gradient, pill Next button |
| 5 | Location permission | Why it's needed, allow button | Illustration + gradient button |
| 6 | Discover | Swipeable card stack, pass / super like / like buttons | Photo indicator bars, dark fade for name + chips; pass grey, super like gold, like gradient |
| 7 | Profile detail | Photo carousel, bio, interests, distance, report | Tint chips |
| 8 | It's a Match | Both photos, "Send message" / "Keep swiping" | Ink background, gradient title, overlapping avatars with heart badge |
| 9 | Matches list | New matches row, conversations with unread badge | Pink ring on unopened matches |
| 10 | Chat | Messages, input, unmatch / block menu | Received bubbles white with line border; sent bubbles gradient; "Seen" in violet |
| 11 | My profile | Photos, completion %, edit button | Pink completion ring, dashed add-photo tile |
| 12 | Edit profile | Photo grid (reorder), bio, interests | |
| 13 | Discovery settings | Distance slider, age range, show me | Pink slider |
| 14 | Account settings | Notifications, pause, logout, delete account, policies | Delete in error red |

![PairUp app screens](assets/pairup-app-screens.png)

### Admin panel (web + mobile)

Admin web: ink (#1E1B2E) sidebar, gradient for the active item, KPI cards, reports table, sign-ups bar chart. Status pills: error red = open, gold = in review, green = closed/banned. Admin mobile: same modules as a bottom tab bar (Home, Users, Reports, More).

![PairUp admin screens](assets/pairup-admin-screens.png)

Photos in the mockups are color placeholders; build real screens from `PairUpTheme`.

## 14. Development plan

| Weeks | Phase | PairUp app | Admin (mobile + web) | Shared / Firebase |
| --- | --- | --- | --- | --- |
| 1 | Setup | `flutter create`, flavors (dev/prod) | Create Mobile app + Web projects | GitHub repo, branches, CI; Firebase dev + prod; `pairup_shared` package |
| 2 | Design system | Logo, splash, app icon | Admin shell: sidebar / tab bar | `PairUpColors`, `PairUpTheme`, shared widgets, models |
| 3–4 | Auth + onboarding | Phone OTP, Google, Apple; 5 onboarding steps, photo upload | Admin login + role check | Auth service, custom-claim Function, user rules |
| 5–6 | Discovery + swipe | Geo query, card stack, filters, like / pass / super like | — | Swipe rules, indexes, like-limit counter |
| 7 | Matching | Match screen, matches list | — | `onSwipeCreated` match Function |
| 8–9 | Chat + push | Real-time chat, read receipts, typing, FCM | — | Message Function, FCM tokens |
| 10 | Safety | Block, report, unmatch, delete account | — | SafeSearch Function, ban Function |
| 11–12 | Admin core | — | Dashboard, Users, Reports (web + mobile) | Admin rules, stats aggregation |
| 13 | Admin extras | — | Verifications, photo review, notifications, settings (web) | Broadcast push Function |
| 14 | Polish | Animations, empty states, settings | Responsive web layout | Performance, Crashlytics, Analytics |
| 15 | Testing | Widget + integration tests, devices | Admin flows | Rules tests in Firebase Emulator |
| 16 | Release | Play internal testing + TestFlight, store listings | Deploy admin web to Firebase Hosting | Tag `v1.0.0`, prod deploy |

**Milestone checks:**

- [ ] Week 2: all three apps run with the PairUp theme from `pairup_shared`
- [ ] Week 7: two test users can swipe and match on real devices
- [ ] Week 9: chat and push work on Android and iOS
- [ ] Week 12: a moderator can ban a reported user from web and mobile
- [ ] Week 16: beta builds live; admin web live on its own domain

## 15. Monetization, testing and release

**Monetization (phase 2):** freemium tiers (Plus / Gold) with unlimited likes, rewind, see who liked you; one-time boosts and super likes; store billing via RevenueCat.

**Testing checklist:**

- [ ] Security rules tested in the Firebase Emulator Suite
- [ ] Match Function tested for simultaneous likes
- [ ] Low-end Android device and older iPhone tested
- [ ] Push works in foreground, background and killed states
- [ ] Account deletion removes all data

**Store review tips:** provide a demo test account, a clear moderation and report process, and an 18+ age gate.
