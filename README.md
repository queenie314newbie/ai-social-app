# AI Social App

[![Flutter CI](https://github.com/queenie314newbie/ai-social-app/actions/workflows/flutter-build.yml/badge.svg)](https://github.com/queenie314newbie/ai-social-app/actions/workflows/flutter-build.yml)

Through the eyes of AI — a Flutter app exploring three social surfaces: a
TikTok-style video feed, an Instagram-style photo grid, and an AI tool that
drafts captions.

## Status

Scaffold. The UI shell, navigation, theming, tests, and the AI service seam are
in place. The AI backend is a mock (`lib/services/ai_service.dart`), and the
`android/` runner is generated on demand rather than committed — see
[Known gaps](#known-gaps).

## Requirements

- Flutter **stable** (CI tracks the current stable channel)
- Dart 3.4+

## Quick start

```bash
flutter pub get
flutter run
```

Building an APK or app bundle locally:

```bash
flutter build apk --release
flutter build appbundle --release
```

If `android/` is missing, generate it once:

```bash
flutter create --platforms=android --project-name ai_social_app .
```

That command only fills in missing platform files; it does not overwrite
`lib/` or `pubspec.yaml`. Review the diff and commit the result.

## Checks

```bash
flutter analyze                 # static analysis (flutter_lints + custom rules)
flutter test                    # widget + unit tests
flutter test --coverage         # writes coverage/lcov.info
```

CI (`.github/workflows/flutter-build.yml`) runs analyze and test on every pull
request and pushes to `main`, uploads `coverage/lcov.info`, and builds the
release APK and app bundle on `main`.

## Project layout

```
lib/
  main.dart                    # entrypoint
  app.dart                     # MaterialApp; wires theme + HomeShell
  theme/
    app_theme.dart             # light/dark M3 themes from one seed colour
  screens/
    home_shell.dart            # bottom navigation, owns the PageController
    video_feed_screen.dart     # vertically paging feed
    photo_grid_screen.dart     # 3-column grid with semantics labels
    ai_tools_screen.dart       # prompt -> idle/loading/success/error
  services/
    ai_service.dart            # AiService interface + MockAiService
test/
  widget_test.dart             # navigation, swipe sync, scroll retention,
                               #   accessibility labels, AI flow
  ai_service_test.dart         # service contract
  theme_test.dart              # seed colour applied, light/dark split
```

## Design notes

- **Theming.** `AppTheme` builds both palettes with `ColorScheme.fromSeed`.
  Material 3 is on by default and `primarySwatch` no longer sets the primary
  role, so the brand colour used to be silently ignored. `theme_test.dart`
  guards against a regression.
- **Navigation.** `HomeShell` owns a `PageController` (created in `initState`,
  disposed in `dispose`) and syncs it with the `NavigationBar` both ways. While
  a tab-triggered animation is in flight, page-change callbacks are ignored so
  the bar does not flicker via intermediate tabs.
- **AI seam.** Widgets depend on the `AiService` interface, not a provider. The
  mock keeps the loading/success/error paths real and testable, and swapping in
  a real backend is a one-class change.

## Signing

No signing config is committed, so release builds from CI are signed with the
**debug keystore**. They are for demo and internal testing only — do not
distribute them.

To produce a properly signed build, create a keystore, add
`android/key.properties` (gitignored) with `storeFile`, `storePassword`,
`keyAlias`, and `keyPassword`, wire it into `android/app/build.gradle`'s
`signingConfigs`, and pass the values from CI secrets. Never commit a keystore
or its passwords.

## Known gaps

- **AI is mocked.** `MockAiService` returns canned text after a short delay.
  Implement `AiService` to call a real provider.
- **`android/` is not committed.** CI generates it into a temp directory and
  copies in only `android/` (see the workflow). Committing the runner is the
  durable fix, after which that step can be deleted.
- **No signing config** — see [Signing](#signing).
- **`package:flutter/material.dart` is deprecated on current stable** in favour
  of `package:material_ui/material_ui.dart` (as of Flutter 3.47). The app still
  compiles and runs; CI reports the deprecation but does not fail on it
  (`flutter analyze --no-fatal-infos`). Migrating means switching every import
  and adding the `material_ui` dependency — worth doing deliberately, in its
  own change.
- **No localization.** UI strings are hardcoded; adding
  `flutter_localizations` + ARB files is the next step if that is needed.
- **No license chosen yet.** Add a `LICENSE` file before publishing.
- **No golden tests.** Layout regressions are not caught visually.
