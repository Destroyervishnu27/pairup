# pairup_shared

Shared Dart package used by the PairUp user app, admin mobile app and admin web app.

```
lib/
  pairup_shared.dart   Barrel file — the only import the apps use
  src/
    models/            freezed models (AppUser, Swipe, Match, Message, Report, ...)
    services/          Repositories and Firebase services
    providers/         Riverpod providers exposing the services
    theme/             PairUpColors, PairUpTheme, text styles
    widgets/           Shared widgets (PairUpLogo, PairUpGradientButton, ...)
    admin/             Admin screens shared by admin mobile and admin web
    utils/             Converters and helpers
```

After changing a file that uses freezed, json_serializable or riverpod annotations, run:

```bash
dart run build_runner build --delete-conflicting-outputs
```
