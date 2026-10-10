# CLAUDE.md — PairUp

You are building **PairUp**, a Tinder-style dating app, in this repository.
The full spec is `docs/PairUp-Requirements.md` — read it before any task.
The step-by-step build list is `docs/TASKS.md` — work through it in order and tick items off.

## Product in one paragraph

PairUp is a Flutter app for Android + iOS where adults (18+) sign in with Phone OTP / Google / Apple,
create a profile with photos, swipe on nearby people, match on mutual likes, and chat in real time.
An Admin app (Flutter Android/iOS + Flutter Web) lets moderators see stats, handle reports and ban users.
Backend is Firebase only: Auth, Firestore, Storage, Cloud Functions (TypeScript), FCM, Hosting, App Check.

## Repository layout (do not change folder names)

```
docs/                     Requirements + TASKS.md + design images (docs/assets)
firebase/                 firestore.rules, storage.rules, firestore.indexes.json, functions/ (TypeScript)
shared/pairup_shared/     Dart package: models, services/repositories, theme, shared widgets, shared admin screens
Admin App/Mobile app/     Flutter app (android, ios)  — pubspec name: pairup_admin_mobile
Admin App/Web/            Flutter app (web)           — pubspec name: pairup_admin_web
Pair Up App/              Flutter app (android, ios)  — pubspec name: pairup_app
```

- Folder names contain spaces. ALWAYS quote paths in shell commands: `cd "Pair Up App"`, `cd "Admin App/Mobile app"`.
- Apps depend on the shared package by path:
  - `Pair Up App/pubspec.yaml` → `pairup_shared: { path: ../shared/pairup_shared }`
  - `Admin App/*/pubspec.yaml` → `pairup_shared: { path: ../../shared/pairup_shared }`
- Org / bundle id: `com.infinityworld` → apps `com.infinityworld.pairup`, `com.infinityworld.pairup.admin` (admin mobile), web has no bundle id.
- `firebase.json` at repo root points to `firebase/` for rules, indexes, functions and to `Admin App/Web/build/web` for hosting.

## Tech decisions (fixed — don't swap without asking)

- Flutter stable, Dart 3, null safety, Material 3.
- State: **Riverpod** (`flutter_riverpod`, `riverpod_annotation` + `riverpod_generator`).
- Routing: **go_router** with auth/onboarding redirects.
- Models: **freezed** + **json_serializable**; Firestore `Timestamp` via a `TimestampConverter` in shared.
- Fonts: **google_fonts** Poppins.
- Firebase: firebase_core, firebase_auth, cloud_firestore, firebase_storage, firebase_messaging,
  firebase_app_check, firebase_crashlytics, firebase_analytics; google_sign_in, sign_in_with_apple.
- Discovery: geolocator + geoflutterfire_plus. Swiping: flutter_card_swiper.
- Images: image_picker, image_cropper, flutter_image_compress, cached_network_image.
- Admin web: fl_chart, data_table_2.
- Cloud Functions: 2nd gen, Node 22, TypeScript, `firebase-functions` v6+, `firebase-admin`, region `asia-south1`.

## Brand / theme — use everywhere, never hard-code hex in apps

All colors come from `PairUpColors` in `shared/pairup_shared/lib/src/theme/pairup_colors.dart`:

| Name | Hex |
| --- | --- |
| primary (Pair Pink) | #FF3D6E |
| secondary (Up Violet) | #7B3FE4 |
| brandGradient | LinearGradient(topLeft→bottomRight, [#FF3D6E, #7B3FE4]) |
| ink | #1E1B2E |
| muted | #6E6A7C |
| background | #FFF7FA |
| surface | #FFFFFF |
| line | #F1E6EC |
| tint | #FFE4EC |
| superLike | #FFB020 |
| success | #22C55E |
| error | #E5484D |

`PairUpTheme.light()` builds `ThemeData` (Material 3, ColorScheme from these colors, Poppins text theme,
pill buttons radius 24 height 48, cards radius 18, input fields radius 14 with pink focus border,
scaffold background = background). Primary CTAs use the `PairUpGradientButton` shared widget.
Visual reference: `docs/assets/pairup-app-screens.png`, `docs/assets/pairup-admin-screens.png`, logo `docs/assets/pairup-logo.png`.
The logo is two white hearts (right one raised) on a rounded-square gradient; recreate it as a
`PairUpLogo` widget with `CustomPainter` (source SVG in `docs/assets/pairup-logo-source.html`).

## Firestore model (summary — full table in requirements §9)

`users/{uid}` public profile · `users/{uid}/private/data` phone, dob, location, fcmTokens, likesToday ·
`users/{uid}/swipes/{targetUid}` · `matches/{uidA_uidB sorted}` + `messages/` · `reports` · `blocks` ·
`adminSettings/app` · `stats/daily_YYYY-MM-DD`.
Matches are created ONLY by the `onSwipeCreated` Cloud Function. Clients never write `matches`.

## How to work in this repo

1. Before coding, open `docs/TASKS.md`, find the first unchecked task, and tell me which task you are starting.
2. Do ONE task (or one clearly related group) at a time. Keep changes inside the folders that task names.
3. After each task:
   - run `flutter analyze` in every package you touched (and `npm run build` in `firebase/functions` if touched),
   - fix all errors and warnings,
   - run tests that exist (`flutter test`),
   - tick the task in `docs/TASKS.md`,
   - suggest a conventional commit message, e.g. `feat(shared): add PairUp theme`, and commit when I say yes.
4. After changing models with freezed/json/riverpod annotations run:
   `dart run build_runner build --delete-conflicting-outputs` in that package.
5. If something needs my action (Firebase console, Apple/Google keys, SHA fingerprints, `flutterfire configure`,
   running on a device), stop and give me exact step-by-step instructions instead of guessing.
6. Ask before adding a package that is not listed above, or before changing the folder structure or data model.

## Code conventions

- Feature-first folders inside each app: `lib/app/` (router, app widget, env), `lib/features/<feature>/{presentation,application}/`, `lib/widgets/`.
- Repositories and services live in `pairup_shared/lib/src/services/` and are exposed through Riverpod providers in `pairup_shared/lib/src/providers/`.
- Export public API of the shared package from `pairup_shared/lib/pairup_shared.dart`.
- File names snake_case, classes PascalCase, one widget per file for screens.
- No business logic in widgets; screens read providers.
- Handle loading / error / empty states on every screen that loads data.
- User-facing strings in English for now; keep them in `lib/app/strings.dart` per app.
- Never log or print phone numbers, DOB, locations or tokens.

## Git / GitHub

- Branches: `main` (release), `develop` (integration), `feature/<name>`, `fix/<name>`.
- Conventional commits with scopes: `app`, `admin-mobile`, `admin-web`, `shared`, `firebase`, `docs`.
- Never commit: `google-services.json`, `GoogleService-Info.plist`, `lib/firebase_options*.dart`,
  `*.jks`, `*.keystore`, `key.properties`, `.env`, `firebase/functions/lib/`, `node_modules/`, build outputs.

## Useful commands

```bash
# shared package
cd shared/pairup_shared && flutter pub get && dart run build_runner build --delete-conflicting-outputs

# user app
cd "Pair Up App" && flutter pub get && flutter run

# admin
cd "Admin App/Mobile app" && flutter run
cd "Admin App/Web" && flutter run -d chrome

# firebase
cd firebase/functions && npm install && npm run build
firebase emulators:start      # from repo root
firebase deploy --only firestore:rules,firestore:indexes,storage,functions
```
