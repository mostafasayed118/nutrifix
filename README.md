# NutriFix — Fitness & Nutrition AI App

A feature-rich fitness and wellness app for Android and iOS (the only platform targets in this repo): workout tracking, meal planning, sleep & water tracking, BMI, medicine reminders, and AI-powered nutrition/workout generators (River). Accounts use Firebase Authentication (email/password) with a write-only Firestore copy of the user profile; an offline fallback lives behind `LocalAuth.enabled` (see `lib/core/auth/local_auth.dart`).

## Features

- **Auth & onboarding** — login, register, complete profile, goal selection.
- **Home dashboard** — activity overview, notifications, finished workouts.
- **Workout tracker** — schedule browsing and CRUD, workout details, AI plan generation.
- **Meal planner** — schedules, food details, AI meal plan generation.
- **Sleep tracker** — schedule browsing, learning content, and recurring bed/wake alarms.
- **Water tracker** — daily hydration logging.
- **BMI calculator** — input + results with health categories.
- **River AI modules** — calorie/nutrition scanning, AI meal plans, AI workout plans with form → result → saved-requests flows.
- **Medicine reminders** — recurring medication notifications with local scheduling and persistence.
- **Photo progress** — camera/gallery capture, side-by-side comparison, and delete.
- **Notifications** — `flutter_local_notifications` + timezone handling.
- **Dark mode** — Profile → Dark Mode switch, persisted across launches by `ThemeController`.

## Architecture

```
lib/
├── app/             # route table + composition roots (service providers, account scopes)
├── common/          # shared date/time formatting helpers
├── core/            # controllers, repositories, models, services, settings, helpers
├── forget_password/ # password recovery screens
├── river_calories/ # AI calorie scanning (River)
├── river_meal/     # AI meal plans (River)
├── river_workout/  # AI workout plans (River)
├── l10n/            # gen-l10n ARB sources + generated localizations
├── notification/    # flutter_local_notifications wrapper
├── view/            # screens: auth, home, workouts, meals, sleep, water, bmi, reminders, photo progress
└── widget/          # shared widgets + loaders
```

State management: Riverpod (`flutter_riverpod`, manual providers) for screen state, with local `setState` only for ephemeral widget state. Navigation uses the native `Navigator` through the central route table in `lib/app/app_routes.dart`. Persistence uses `AppStorage`, a JSON facade over `shared_preferences`.

## Theming & contrast

`AppColor` (`lib/core/utils/app_colors.dart`) is the single palette: `AppColor.isDark` flips every getter, so one flag re-themes the whole app. The foreground tokens are theme-agnostic — they keep their meaning in either theme:

| Token | Meaning |
| --- | --- |
| `onPrimary` | Foreground on a filled brand surface (CTA label, brand badge) — light in both themes. |
| `onSecondary` | Foreground on a secondary/tertiary brand surface — light in both themes. |
| `onStatus` | Dark ink on the bright status surfaces (amber / red toasts) — dark in both themes. |
| `onPrimarySurface` | Body-text ink on `primarySurface` — dark ink in light, light ink in dark. |
| `primarySurface` | Filled brand surface (primary CTAs, filled chips, success toast). |
| `scrim` | Dim layer behind modals and image overlays. |
| `shadow` | Elevated-surface shadow tint (replaces `Colors.black12` / `black26`). |
| `divider` | Hairline separator tint. |
| `info` / `danger` / `success` / `warning` | Status accents: informational, destructive, green status, amber status. |
| `primaryText` | Brand green as label ink — light `#2F7D34`, dark `#8BD99B`. |
| `primaryBorder` | Brand green as a UI-component boundary stroke (input borders, focused borders, cursors) — light `#2F7D34`, dark `#8BD99B`. |
| `dangerText` | Destructive red as label ink — light `#B3261E`, dark `#FFB4AB`. |
| `successText` | Green status as label ink — light `#1B5E20`, dark `#9ADFA4`. |
| `warningText` | Amber status as label ink — light `#8A5B00`, dark `#FFD27A`. |
| `dangerSoftText` | Soft red as label ink — light `#B01B4B`, dark `#FFB1C6`. |
| `surfaceMuted` | Muted page and card surface. |
| `textSecondary` | Secondary label text. |

Measured WCAG 2.2 contrast floors, pinned by the tests in `test/a11y/`:

- `primarySurface` under `onPrimary`: **3.94:1 light / 4.74:1 dark**. The light theme clears the large-text floor (3:1) only, so a label on a filled brand CTA has to be large text (18.66px bold — the water tracker CTA uses 19px w700) or the surface has to get deeper.
- The original brand green `#4CAF50` (`primaryColor1`) tops out at **2.78:1** against white: it is kept for accents only (gradients, icons on light surfaces, progress fills), never as a surface under text.
- The bright status surfaces keep their hue in either theme, so their toasts carry dark ink (`onStatus`) instead of white: 10.27:1 on the amber warning surface, 4.84:1 on the red error surface (light theme). The success toast uses `onPrimarySurface`: 4.52:1 light / 4.74:1 dark.
- The three `*Text` tokens are the only brand inks allowed on a card surface, and each clears the WCAG 2.2 body-text floor (4.5:1) on `AppColor.white` in both themes: `primaryText` **4.90:1 light / 10.09:1 dark**, `dangerText` **6.26:1 light / 9.99:1 dark**, `successText` **7.53:1 light / 10.87:1 dark**. Their surface twins (`primaryColor1` 2.66:1, `danger` 3.52:1, `success` 2.11:1 on the light card) stay fills, borders and chart series only — `test/a11y/theme_literal_audit_test.dart` fails the build if one of them is used as a label again.
- The two status text twins close the same gap for the amber and soft-red fills: `warningText` **5.62:1 light / 11.91:1 dark** and `dangerSoftText` **6.47:1 light / 9.98:1 dark** on the card surface. Their surface twins (`warning` 1.66:1, `dangerSoft` 2.96:1 on the light card) stay ring fills and toast surfaces. The BMI result page labels ("UnderWeight", "OverWeight", "OBESE") read their ink from `BMIController.colorStattusText`, so every status now carries a hue-matched label that clears body text instead of falling back to neutral ink.
- `primaryBorder` is the brand green as a **UI-component boundary** (input borders, focused borders, text cursors): **4.90:1 light / 10.09:1 dark** on `AppColor.white`, both above the WCAG 2.2 1.4.11 floor of 3:1. It carries the same values as `primaryText` but stays a separate token so the boundary role is explicit at each call site; `primaryColor1` (2.66:1 light) stays on fills, gradients, progress fills and chart series only.

## Configuration

Create a local `dart_defines.json` in the repo root (it is gitignored):

```json
{"RIVER_API_BASE_URL": "https://your-worker-host/v1/chat/completions"}
```

Optionally add `DEMO_AUTH_EMAIL` and `DEMO_AUTH_PASSWORD` to the same file to get a built-in demo account. It is only honoured in debug builds (`LocalAuth.hasDemoAccount` checks `kDebugMode`), so it cannot be used to enter a release build.

Values are passed at build time (never hardcode them). Firebase is configured through `firebase_options.dart` (`google-services.json` is gitignored).

## River AI setup

The app has one supported mode: the backend proxy. No provider key is compiled into
the app.

- Deploy the Worker in `tools/river-proxy/` — it holds the River key server-side and
  adds the upstream `Authorization` header itself.
- Point the app at it:

```bash
flutter run \
  --dart-define=RIVER_API_BASE_URL=https://your-worker-host/v1/chat/completions
```

- The app sends the signed-in user's **Firebase ID token** as its bearer token.
  The Worker verifies that token against Google's securetoken JWKS (project,
  audience, issuer, expiry and subject), then rate-limits per Firebase UID
  (20/min) and per IP (60/min). AI features therefore require a signed-in user.
- The Worker allowlists the model IDs, accepts user-only messages, and rebuilds
  the upstream payload from validated fields, so the proxy is not a
  general-purpose relay. See `tools/river-proxy/README.md` for the deploy steps
  (`wrangler secret put RIVER_API_KEY`, `wrangler deploy`).

The River provider key and the old shared client token are no longer read by the
client. `RIVER_API_BASE_URL` must use HTTPS (plain HTTP is accepted only for
loopback hosts in debug builds).

The AI model is selectable in-app on the workout plan, meal plan, and calorie scanner screens. Available models: DeepSeek V4.1 Flash (default), DeepSeek V4.1 Flash 1017, GLM 5.3 Flash, and Nemotron 3.5 Super VL.

## Getting started

```bash
flutter pub get
flutter run --dart-define-from-file=dart_defines.json
```

## Internationalization

English (`en`) and Arabic (`ar`) are wired through Flutter's `gen-l10n` pipeline:

- ARB sources live in `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`; `l10n.yaml` generates `lib/l10n/app_localizations.dart` (run `flutter gen-l10n`, or `flutter pub get`/build).
- `LocaleController` (`lib/core/settings/locale_controller.dart`) owns the active locale, persists it under the `appLocale` storage key, and the root `MaterialApp` consumes it through a provider watch.
- Profile → Other → Language switches between English and العربية; `GlobalMaterialLocalizations` then flips the app to RTL.

Localized today: the ARB carries 616 keys in both `en` and `ar`, and the UI resolves them through `AppStrings`, a locale-aware facade over `AppLocalizations` that is generated from the ARB by `tools/generate_app_strings.dart`. Before a localization is attached (and inside unit tests) each member falls back to the generated English `AppLocalizationsEn`, so the ARB remains the single source of truth. Privacy Policy section bodies remain English by design.

## Android release

Release builds use the keystore at `android/app/upload-keystore.jks`, with credentials in `android/key.properties`. Both files are gitignored — back them up securely; losing the keystore blocks future updates to the app's Play Store listing. Application id: `com.nutrifix.app`.

```bash
flutter build appbundle --release --dart-define-from-file=dart_defines.json
```

APK alternative, one artifact per ABI:

```bash
flutter build apk --release --split-per-abi --dart-define-from-file=dart_defines.json
```

Release builds require a proxy URL: build with
`--dart-define=RIVER_API_BASE_URL=https://your-worker-host/v1/chat/completions`
(or include it in `dart_defines.json`). Without it, AI calls fail closed with a
configuration error before any network request. There is no direct-key path and
no provider key in the binary; the Worker authenticates each user with a
Firebase ID token (see `tools/river-proxy/`).

Verified build proof (Flutter 3.47.5, Android SDK 37, 2026-10-22):

| Artifact | Result |
|---|---|
| `flutter build apk --debug` | exit 0, `app-debug.apk` 166.4 MB |
| `flutter build apk --release --split-per-abi` | exit 0 — armeabi-v7a 26.7 MB, arm64-v8a 28.6 MB, x86_64 30.1 MB |
| Package id (both) | `com.nutrifix.app`, label `NutriFix`, minSdk 24, targetSdk/compileSdk 36 |
| Release signature | APK Signature Scheme v2, certificate SHA-256 `b87bf1c6…bdcbd5` — different from the debug key `b99523da…f59703` (the upload keystore is really in use) |

Release APKs are built without `--dart-define-from-file` in that verification, so they contain no River endpoint or credential; AI calls fail closed until a proxy URL is supplied at build time.

## Backend protection

**App Check** activates at startup through `AppCheckService`: Play Integrity on Android release, App Attest on iOS release, and the debug providers in debug builds. Activation failure is logged and never blocks startup. To enforce it (console steps, once per project):

1. Firebase Console → App Check → Apps → register **Play Integrity** (Android) and **App Attest** (iOS).
2. For debug builds, copy the debug token printed in the logs and add it under App Check → Apps → Manage debug tokens.
3. Firebase Console → App Check → **Firestore** and **Authentication** → Enforce.

**Worker rate limiting** is bound in `tools/river-proxy/wrangler.toml`
(`USER_RATE_LIMITER`, 20 requests / 60 s per Firebase UID; `IP_RATE_LIMITER`,
60 requests / 60 s per client IP). The IP limit runs before token verification so
junk tokens cannot drive JWKS traffic. Deploy with `npx wrangler deploy`; when a
binding is absent (local dev), the Worker skips that limiter. Responses over the
limit are JSON `429` with `Retry-After: 60`. Firestore itself has no per-project
rate-limit setting — ownership rules plus App Check enforcement are the abuse
controls.

## iOS release

- Bundle identifier: `com.nutrifix.app` (test target: `com.nutrifix.app.RunnerTests`).
- Minimum iOS deployment target: 13.0 (`project.pbxproj` + `ios/Flutter/AppFrameworkInfo.plist`).
- Build from a macOS host: run `flutter pub get`, then `cd ios && pod install`, then open `ios/Runner.xcworkspace` (not the `.xcodeproj`).
- `DEVELOPMENT_TEAM` / code signing must be set in Xcode with the owner's Apple Developer account — this cannot be done on Windows.
- Firebase is registered for both platforms under `com.nutrifix.app` (project `nutrifix-8650f`). `GoogleService-Info.plist` is generated for that bundle id; regenerate it with `flutterfire configure` if the bundle id ever changes.

## Status & notes

- Recovery: deps pinned, `lints` migrated, `dart_defines.json` / keystore / `google-services.json` gitignored, River keys kept out of source, Gradle/AGP/Kotlin upgraded. `lib/firebase_options.dart` stays committed because FlutterFire needs it and it contains client identifiers only; restrict those keys to the Android package/SHA and iOS bundle ID in Google Cloud.
- ⚠️ Known debt (the live list is the **Known limitations** section below; the old `RECOVERY_PLAN.md` was retired as a stale historical snapshot): the vendored `dev_lib/` and the Provider/RxDart state layer are gone and `flutter analyze` is clean. Screen state is Riverpod; a few static stores persist schedules/photos/medicines locally. What is left is deployment-side — iOS signing, App Check / email-verification enforcement, and edge attestation for the River proxy (Firebase ID-token verification, per-UID/per-IP limits, model allowlist and payload caps are in place, see `tools/river-proxy/README.md`).
- `intl` resolves to `^0.20.3` (the version `flutter_localizations` requires) with no `dependency_overrides`. The schedule screens use the local `WeekDateStrip` widget instead of `calendar_agenda`, which was the only package pinning `intl` back.

## CI

`.github/workflows/ci.yml` runs on pushes to `main` and on pull requests. It installs dependencies, fails on unformatted `lib`/`test`/coverage-gate files, runs `flutter analyze --fatal-infos`, runs `flutter test --coverage`, enforces the 70% coverage floor with `tools/check_coverage.dart 70.0`, runs the River proxy Worker tests with `node --test`, verifies `flutter build apk --debug` still compiles (after freeing runner disk space), and uploads `coverage/lcov.info` as a build artifact.

The repository lives at `https://github.com/mostafasayed118/nutrifix` (public) and `main` is green on every step above.

## Known limitations

- Tests: 826 passed, 0 skipped (full suite at `7bd1580`, 2026-12-07).
- Coverage: 80.18% lcov of loaded lines (11026/13751 at `7bd1580`; `flutter test --coverage`; CI enforces the 70% floor). Unimported files are absent from lcov.
- Upgrading from a pre-Riverpod build: the old `get_storage` cache is not migrated. Saved workout/meal plans, water history, the cached local profile, the AI-consent flag, the theme and the locale reset once, because the legacy file is deleted on first launch; Firebase account data, medicines and progress photos are kept. The same file used to survive logout, so the wipe now deletes it too.
- Localization: 616 ARB keys in `en` and `ar`, RTL included.
- Dark mode: available — Profile → Dark Mode switch, persisted by `ThemeController`.
- State management: Riverpod for screen state; static stores persist schedules, photos, water and medicines locally.
- Implemented: sleep alarms, photo progress, workout/meal schedule CRUD, dashboard stats, achievements, contact address, i18n en/ar + RTL, BLoC layer removed, no BlankView/no-op handlers.
- Accounts use Firebase Authentication (email/password) and write the `users` / `usersExtraInfo` documents scoped by `uid`. `LocalAuth.enabled` is `false`; set it to `true` only to run without a Firebase project, where registration/login instead persist a PBKDF2-HMAC-SHA256 verifier (100k rounds) in `AppStorage`. Entries without the current KDF marker or iteration count (including legacy single-round hashes) are rejected.
- The profile is written to Firestore at `users/{uid}` / `usersExtraInfo/{uid}` and, in offline mode, persisted through `LocalProfile` (`lib/core/settings/local_profile.dart`), which merges instead of overwriting so editing cannot erase earlier answers. It is also read back: at sign-in `ProfileSyncService` fetches both documents and merges them into the local profile, with local values winning on conflict (`lib/core/data/repositories/profile_sync_service.dart:133,165-173`). There is no UI screen that displays the Firestore copy, so the local profile stays what the UI reads.
- Notification scheduling: medicine reminders use exact alarms (`exactAllowWhileIdle`, `lib/view/reminder/medicine_reminder_scheduler.dart:18-19`), backed by `SCHEDULE_EXACT_ALARM` (`AndroidManifest.xml:5`) and the Play Store justification in `docs/play-store-exact-alarm-justification.md`; sleep alarms stay inexact (`inexactAllowWhileIdle`, `lib/view/sleep_tracker/sleep_alarm_scheduler.dart:210`), so Android may delay them under Doze.
- Health visuals: the step counter and heart rate show the values entered manually in the app (`ManualHealthStore`), or `--` until the user enters them; no sensor or Health Connect source is wired up. The workout charts are drawn from the real workout schedule (`WorkoutTrend` over `WorkoutScheduleRepository`), not fixed sample data.
- Remaining deployment work: iOS `DEVELOPMENT_TEAM` signing, App Check plus `email_verified` enforcement in Firebase, and edge attestation on the River proxy (Firebase ID-token verification, per-UID/per-IP limits, model allowlist, body/image caps and upstream timeout are in place).
- Firebase project `nutrifix-8650f`: Android app `com.nutrifix.app` and iOS app `com.nutrifix.app` are registered, Email/Password is enabled, and the default Firestore database is Native/Standard in `eur3` on the free tier. `google-services.json`, `GoogleService-Info.plist`, and `lib/firebase_options.dart` all point at it. The Gradle `google-services` plugin is intentionally **not** applied: Firebase is initialised from `firebase_options.dart`, so a fresh clone (and CI) builds without the gitignored `google-services.json`. Add the plugin back — plus a CI secret holding the file — only if you introduce native modules such as Messaging or Analytics.
- Toolchain deprecation warnings on `flutter build`: Gradle 9.1.0 (wrapper, meets Flutter's >= 9.1.0), AGP 8.11.1 (>= 9.0.1), Kotlin 2.2.20 (>= 2.3.20). Builds pass today; plan the AGP/Kotlin upgrade before the next Flutter major.

## Security

Firestore access is locked down by `firestore.rules`. Deploy it with:

```bash
firebase deploy --only firestore:rules
```

`.firebaserc` pins the default project to `nutrifix-8650f`, so no `--project` flag is needed. The hardened rules key each document by UID (`users/{uid}`, `usersExtraInfo/{uid}`), require the request `uid` to match the authenticated UID on every write, keep `uid` immutable, allow-list the document fields and cap their sizes, and deny every other path.

Writes additionally require `request.auth.token.email_verified == true`; reads and deletes stay owner-only. The version deployed on 2026-11-29 is the older 2,596 B rules file without that write check; the current 2,991 B version on this commit still needs to be deployed and re-verified against the live project (owner create/read 200, foreign-`uid` create 403, unauthenticated read 403). Deploying the rules and enabling App Check are owner-side Firebase-console steps, not code-only changes.

### Data at rest (PII)

Profile and health data (name, phone, date of birth, weight, height, gender, schedules and reminders) is stored in app-private `SharedPreferences` as plaintext JSON, alongside photo files in the app sandbox. This is accepted as-is: the mitigations are the OS sandbox, `android:allowBackup="false"` with the `data_extraction_rules.xml` cloud-backup / device-transfer exclusions, `FLAG_SECURE` on the Android window (`MainActivity.kt`), and iOS file protection (`FileProtectionType.complete` in `AppDelegate.swift`). `flutter_secure_storage` (Keystore/Keychain-backed) is the upgrade path if Play Data Safety or the threat model requires encrypting these values at rest.

## License

All rights reserved. Demo/portfolio project.