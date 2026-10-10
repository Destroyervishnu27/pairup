# PairUp

Tinder-style dating app — Flutter (Android + iOS) with a Flutter Admin app (mobile + web), backed by Firebase.

- Spec: [docs/PairUp-Requirements.md](docs/PairUp-Requirements.md)
- Build tasks: [docs/TASKS.md](docs/TASKS.md)
- Instructions for Claude Code: [CLAUDE.md](CLAUDE.md)

## Start in VS Code with Claude Code

1. Unzip this folder somewhere without OneDrive sync, e.g. `D:\Projects\PairUp` or `~/Projects/PairUp`.
2. VS Code → **File → Open Folder…** → select the `PairUp` folder (the one that contains `CLAUDE.md`).
3. Open the Claude Code panel and send this first message:

```
Read CLAUDE.md, docs/PairUp-Requirements.md and docs/TASKS.md.
Then start with Phase 0, task 0.1. Do one task at a time, tick it in docs/TASKS.md
when analyze is clean, suggest a commit message, and wait for my OK before the next task.
```

4. For each next step just say: `continue with the next task in docs/TASKS.md`.

## Before you start (install once)

- Flutter SDK (stable) + Android Studio (Android SDK, emulator); Xcode on a Mac for iOS
- Node.js 20+
- Firebase CLI: `npm install -g firebase-tools` then `firebase login`
- FlutterFire CLI: `dart pub global activate flutterfire_cli`
- Git + a GitHub account

## Folder structure

```
docs/                     Requirements doc + Development Plan + design images
firebase/                 Shared Firestore/Storage security rules + Cloud Functions
shared/pairup_shared/     Shared Dart package: models, Firebase services, theme
Admin App/Mobile app/     Flutter app — Android + iOS (Admin)
Admin App/Web/            Flutter web build of the Admin panel
Pair Up App/              Flutter app — Android + iOS
```

Folder names contain spaces, so always quote the paths in a terminal.

## Run the apps

Run every command from the repository root. Build the shared package first, because all three apps depend on it.

```bash
# Shared package (run again after changing models or providers)
cd shared/pairup_shared
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# PairUp user app (Android / iOS)
cd "Pair Up App"
flutter pub get
flutter run

# Admin mobile app (Android / iOS)
cd "Admin App/Mobile app"
flutter pub get
flutter run

# Admin web panel
cd "Admin App/Web"
flutter pub get
flutter run -d chrome
```

iOS builds need a Mac with Xcode.

### Environments

Each app picks its Firebase project with `--dart-define=ENV=dev|prod` (default `dev`); the VS Code launch configs set it for you.

```bash
flutter run --dart-define=ENV=dev
flutter build apk --dart-define=ENV=prod
```

The Firebase config files (`lib/firebase_options_dev.dart`, `lib/firebase_options_prod.dart`, `google-services.json`, `GoogleService-Info.plist`) are not committed. On a fresh clone, either run `flutterfire configure` in each app, or run `bash tool/stub_firebase_options.sh` to write placeholders that let the apps analyze and test.

Firebase projects: `pairup-iw-dev` and `pairup-iw-prod`.

Android reads `android/app/google-services.json` natively, and that file belongs to one project at a time. Before a prod Android build, rerun `flutterfire configure` for the prod project so the file matches.

## Firebase

```bash
# Cloud Functions (TypeScript)
cd firebase/functions
npm install
npm run build

# Local emulators (from the repository root)
firebase emulators:start

# Security rules tests (starts the emulators, runs the tests, stops them)
cd firebase/tests && npm install && cd ../..
firebase emulators:exec --only firestore,storage --project demo-pairup "npm --prefix firebase/tests test"

# Cloud Function trigger tests (Firestore emulator)
firebase emulators:exec --only firestore,auth --project demo-pairup "npm --prefix firebase/functions test"

# Deploy rules, indexes and functions
firebase deploy --only firestore:rules,firestore:indexes,storage,functions
```

If a functions deploy stops with "Cannot determine backend specification. Timeout after 10000", the machine was slow to load the code. Give it longer:

```bash
FUNCTIONS_DISCOVERY_TIMEOUT=120 firebase deploy --only functions      # Git Bash
$env:FUNCTIONS_DISCOVERY_TIMEOUT=120; firebase deploy --only functions  # PowerShell
```

The `onPhotoUploaded` function needs Firebase Storage to be enabled in the project before any functions deploy succeeds.

### First admin

Admins sign in with email and password and need a `role` custom claim (`superAdmin`, `moderator` or `viewer`).

1. In the Firebase console, open **Authentication → Users → Add user** and create the account.
2. Give it the superAdmin role, once per project:

```bash
cd firebase/functions
npx tsx scripts/makeSuperAdmin.ts <email> <projectId>
```

The script uses Application Default Credentials: run `gcloud auth application-default login` first, or set `GOOGLE_APPLICATION_CREDENTIALS` to a service-account key file (never commit it). After that, a superAdmin adds other admins from **Admin users** in the web panel.

### Setting up a new Firebase project

A project created from the command line needs a few things the console normally switches on for you:

- **SMS region:** phone sign-in is refused with "SMS unable to be sent until this region enabled" until India is allowed under **Authentication → Settings → SMS region policy**.
- **APIs:** enable Firebase Installations, FCM Registration, Firebase Cloud Messaging, Firebase App Check, Cloud Storage for Firebase and Cloud Vision.
- **Test phone numbers:** dev has `+91 99999 00001` and `+91 99999 00002` with code `123456`, so sign-in can be tested without SMS.

Push notifications also need an up-to-date Google Play services on the phone; an old version fails with `SERVICE_VERSION_UPDATE_REQUIRED` in the device log.

### App Check, Crashlytics and Analytics

- **App Check** is activated in all three apps. Release builds use Play Integrity (Android) and App Attest (iOS). Debug builds use the debug provider: the app prints a debug token on first run, which you register under **App Check → Apps → Manage debug tokens** in the Firebase console.
- **Admin web** turns App Check on only when it is built with a reCAPTCHA Enterprise site key: `flutter build web --dart-define=ENV=prod --dart-define=RECAPTCHA_SITE_KEY=<key>`.
- **Crashlytics** reports crashes from release builds of the user app only.
- **Analytics** records `sign_up`, `profile_complete`, `swipe`, `match` and `message_sent`, with no personal data.

## Git workflow

- Branches: `main` (release), `develop` (integration), `feature/<name>`, `fix/<name>`.
- Conventional commits with scopes `app`, `admin-mobile`, `admin-web`, `shared`, `firebase`, `docs`, e.g. `feat(app): swipe card stack`.
- Never commit Firebase config files, keystores, `key.properties` or `.env` (see `.gitignore`).
