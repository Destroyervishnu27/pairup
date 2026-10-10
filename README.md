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

## Git workflow

- Branches: `main` (release), `develop` (integration), `feature/<name>`, `fix/<name>`.
- Conventional commits with scopes `app`, `admin-mobile`, `admin-web`, `shared`, `firebase`, `docs`, e.g. `feat(app): swipe card stack`.
- Never commit Firebase config files, keystores, `key.properties` or `.env` (see `.gitignore`).
