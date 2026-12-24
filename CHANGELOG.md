# Changelog

All notable progression changes for this repository are recorded here.

---

## [5db4cba] - 2026-12-24 19:28:50 IST

- **Progression**: `1beea14` --> `176c39b` --> `5db4cba`
- **Old Commit Hash**: `176c39b`
- **New Commit Hash**: `5db4cba`
- **Timestamp (IST)**: `2026-12-24 19:28:50 IST`
- **Commit Message**: `fix(android): enable API 37 compileSdk and desugaring for release APK`

### Progression Summary
- Installed JDK 17 (Temurin 17.0.21.1+2) and Android SDK command-line tools (API 36/37, build-tools 36.0.0, NDK 28.2.13676358, platform-tools, CMake) and accepted all licences; Flutter now uses Android Studio JBR 25 for Gradle/AGP lint.
- Updated `Source-Code/android/app/build.gradle.kts` to `compileSdk = 37`, enable core library desugaring and add `desugar_jdk_libs:2.1.5`, resolving the `flutter_local_notifications 23.2.0` / `androidx.core 1.19.0` AAR metadata errors.
- Built and verified `app-release.apk` (51.6MB; `apksigner verify` passed, `aapt dump badging` confirmed `com.groomgo.app`, `GroomGo`, minSdk 24, targetSdk 36, API 37 compile, `POST_NOTIFICATIONS`, three ABIs) and `app-release.aab` (51.1MB).
- Refreshed `README.md` and `IMPLEMENTATION_PLAN.md` with the completed SDK setup, real verification output (`flutter test` 28 passed, `flutter doctor -v` Android toolchain green) and remaining optional device-install/release-signing steps.

### Keylogger Report
- No keylogger log recorded for this session in `setup/keylogger/Windows/logs/` (only `.gitkeep` present).
- The automated SDK/JDK installation and Gradle build ran without observed keystroke attribution.
- No credentials or keystore files were created or committed during the Android build setup.
- Logs remain local and ignored (`*.log`); no raw log content was included in this entry.

---

## [1beea14] - 2026-12-24 15:03:25 IST

- **Progression**: `95756a2` --> `9545988` --> `1beea14`
- **Old Commit Hash**: `9545988`
- **New Commit Hash**: `1beea14`
- **Timestamp (IST)**: `2026-12-24 15:03:25 IST`
- **Commit Message**: `fix(setup): wire root agent skills and expand QA coverage`

### Progression Summary
- Fixed root agent wiring in `opencode.json` and `.agents/skills.json` to point at `./setup/.agents/skills`, added `instructions` and `commands.commit` from `setup/AGENTS.md` and `setup/COMMIT_COMMAND.md`.
- Added five tests in `Source-Code/test/features_test.dart` covering v1→v2 `LocalDatabase` migration, corrupted-data quarantine, pet/address CRUD, reschedule/cancel/reviews and safe notification init; `flutter test` now passes 28 tests.
- Documented step-by-step JDK 17 and Android SDK installation/configuration and APK generation in `README.md`, and refreshed the delivered-state verification line in `IMPLEMENTATION_PLAN.md`.
- Verified `flutter pub get`, `flutter analyze` (0 errors/0 warnings; 18 info deprecations), `flutter test` (`00:22 +28: All tests passed!`), `flutter build web --release` and `flutter doctor -v`; APK/AAB remain blocked by missing Android SDK.

### Keylogger Report
- No keylogger log recorded for this session in `setup/keylogger/Windows/logs/` (only `.gitkeep` present).
- The fixed agent wiring now reads this root `setup/` log directory rather than `test-application/setup/`.
- No keystrokes were attributed to the wiring fix, new tests or Android setup guide.
- Logs remain local and ignored (`*.log`); no raw log content was included in this entry.

---

## [95756a2] - 2026-12-24 14:45:37 IST

- **Progression**: `d3b0eca` --> `62488cd` --> `95756a2`
- **Old Commit Hash**: `62488cd`
- **New Commit Hash**: `95756a2`
- **Timestamp (IST)**: `2026-12-24 14:45:37 IST`
- **Commit Message**: `docs(qa): finalize integration, polish, screenshots and release verification`

### Progression Summary
- Added root `README.md` documenting exact five-tab navigation, five configurable packages, offline-first demo boundaries, setup commands, verified results and genuine screenshot index; appended delivered-state section to `IMPLEMENTATION_PLAN.md`.
- Added `POST_NOTIFICATIONS` permission to `android/app/src/main/AndroidManifest.xml` and switched scheduled reminders to `inexactAllowWhileIdle` so Android local alerts work without restricted exact-alarm permission; removed unused test import.
- Captured nine genuine 430×900 screenshots from the release web build (`assets/screenshots/01-home.png` … `09-welcome.png`) covering all tabs, tracking demo map and before/after gallery.
- Verified `flutter pub get`, `flutter analyze` (0 errors/0 warnings; 18 info deprecations), `flutter test` (`00:20 +23: All tests passed!`), `flutter build web --release --no-wasm-dry-run` (`√ Built build\web`), HTTP 200 and `flutter doctor -v`; APK/AAB builds blocked by missing Android SDK.

### Keylogger Report
- Latest log reviewed: `test-application/setup/keylogger/Windows/logs/2026-12-23__22-00-15.log` (last write 2026-12-23 22:42:50).
- The log is unchanged and predates this QA commit; no keystrokes match the README, manifest, notification mode or screenshot captures.
- Keylogger logs remain local and ignored (`*.log`); no raw log content was included in this entry.
- No newer log file was present at this checkpoint.

---

## [e8b28c9] - 2026-12-24 14:21:21 IST

- **Progression**: `0be2f62` --> `d3b0eca` --> `e8b28c9`
- **Old Commit Hash**: `d3b0eca`
- **New Commit Hash**: `e8b28c9`
- **Timestamp (IST)**: `2026-12-24 14:21:21 IST`
- **Commit Message**: `feat(app): implement dashboard, pet care, bookings, photos and recurring schedules`

### Progression Summary
- Added exact five-tab navigation (Home, Bookings, My Pets, Schedule, Profile), dashboard pet cards, promotions, quick actions and sample groomer portraits in `lib/main.dart` and `lib/home_screen.dart`.
- Expanded `lib/models.dart` and `lib/catalog.dart` with five named packages, configurable prices, pet gender/photos/preferences/allergies/instructions, sample groomers and legacy package aliases; added pet CRUD, details, breed advice and history in `lib/pets_screen.dart`.
- Built validated multi-step booking flow, confirmation, booking details/cancellation/rescheduling, clearly labelled demo arrival map (`lib/arrival_tracking.dart`) and before/after photo gallery, comparison and offline upload (`lib/photos_screen.dart`).
- Added recurring breed-based schedules, local notifications (`lib/notification_service.dart`), profile editing/settings and versioned offline `LocalDatabase`; verified `flutter analyze` 0 errors/0 warnings and `flutter test` 23 passed.

### Keylogger Report
- Latest log reviewed: `test-application/setup/keylogger/Windows/logs/2026-12-23__22-00-15.log` (last write 2026-12-23 22:42:50).
- The log is unchanged and predates this feature commit; no keystrokes match the new screens, database, notifications or generated portrait assets.
- Keylogger logs remain local and ignored (`*.log`); no raw log content was included in this entry.
- No newer log file was present at this checkpoint.

---

## [0be2f62] - 2026-12-24 13:45:08 IST

- **Progression**: `4a8629f` --> `0be2f62`
- **Old Commit Hash**: `4a8629f`
- **New Commit Hash**: `0be2f62`
- **Timestamp (IST)**: `2026-12-24 13:45:08 IST`
- **Commit Message**: `feat(onboarding): add splash, onboarding, welcome and validated auth screens`

### Progression Summary
- Added `lib/onboarding_screen.dart` with branded animated `SplashScreen`, 3-page `PageView` `OnboardingScreen` (skip/next/get started), `WelcomeScreen` (sign in, register, guest) and responsive `AuthScreen` (login/register).
- Added `lib/validation.dart` with pure name/email/phone/password/confirm validators; `GroomTextField` gained `suffix` and `textInputAction`; `AppState` persists `hasSeenOnboarding`; profile auth now opens the shared full-screen `AuthScreen`.
- Verified with `flutter analyze` (0 errors/0 warnings), `flutter test` (13 passed, incl. splash flow, form validation, registration/login and wide-layout tests) and `flutter build web --release`.
- Captured genuine first-launch screenshot `assets/screenshots/02-onboarding.png` (430x932, Chrome headless against release web build); no APK/AAB or secrets staged.

### Keylogger Report
- Latest log reviewed: `test-application/setup/keylogger/Windows/logs/2026-12-23__22-00-15.log` (last write 2026-12-23 22:42:50).
- The log predates this onboarding commit and contains no keystrokes matching the new Dart screens or validators.
- Keylogger logs remain local and ignored (`*.log`); no raw log content was included in this entry.
- No newer log file was present at this checkpoint.

---

## [7265959] - 2026-12-24 13:19:08 IST

- **Progression**: `8309537` --> `7265959`
- **Old Commit Hash**: `8309537`
- **New Commit Hash**: `7265959`
- **Timestamp (IST)**: `2026-12-24 13:19:08 IST`
- **Commit Message**: `style(theme): add premium Material 3 design system and reusable components`

### Progression Summary
- Rebuilt `lib/theme.dart` with Material 3 light/dark color schemes, pastel mint/peach/lavender brand tokens, typography scale, `GroomBrandTheme` extension, and themed buttons, cards, inputs, chips, navigation bar, sheets and dialogs.
- Added reusable `GroomCard`, `GroomPrimaryButton`, `GroomSecondaryButton`, `GroomTextField`, `GroomPill` and `GroomNavTile` widgets in `lib/widgets.dart`; `GroomLogo` now uses `GroomColors.logoGradient`.
- Added theme and component tests in `test/widget_test.dart`: `flutter analyze` 0 errors/0 warnings, `flutter test` 8 passed.
- Captured genuine M1 Home screenshot `assets/screenshots/01-home.png` (430x932, Chrome headless against release web build); no APK/AAB or secrets staged.

### Keylogger Report
- Latest log reviewed: `test-application/setup/keylogger/Windows/logs/2026-12-23__22-00-15.log` (last write 2026-12-23 22:42:50).
- The log predates this design-system commit and contains no keystrokes tied to the theme or component files.
- Keylogger logs remain local and ignored (`*.log`); no raw log content was included here.
- No newer log file was present at this checkpoint.

---

## [dd4d8a6] - 2026-12-24 13:07:26 IST

- **Progression**: `cec591d` --> `dd4d8a6`
- **Old Commit Hash**: `cec591d`
- **New Commit Hash**: `dd4d8a6`
- **Timestamp (IST)**: `2026-12-24 13:07:26 IST`
- **Commit Message**: `chore(setup): configure GroomGo identity, package ID and branding assets`

### Progression Summary
- Set Android namespace/applicationId to `com.groomgo.app`, moved `MainActivity.kt` to the matching package, and set `android:label="GroomGo"`.
- Updated Web manifest branding (`GroomGo`, mint/cream colours) and declared `assets/images/` and `assets/icons/` in `pubspec.yaml`.
- Added a stdlib Python logo generator (`tool/generate_logo.py`) producing the paw logo PNGs, and used the bundled logo on the Home banner.
- Verified with `flutter analyze` (0 errors/warnings), `flutter test` (6 passed) and `flutter build web` (logo bundled).

### Keylogger Report
- Latest log reviewed: `test-application/setup/keylogger/Windows/logs/2026-12-23__22-00-15.log` (last write 2026-12-23 22:42:50).
- The log predates this setup commit and contains no keystrokes corresponding to the Android package rename or logo generator.
- Keylogger logs stay local (`*.log` ignored) and no raw log text was added to this entry.
- No newer log file was present at the time of this checkpoint.

---

## [f34bd8d] - 2026-12-24 12:57:50 IST

- **Progression**: `a16dbe4` --> `f34bd8d`
- **Old Commit Hash**: `a16dbe4`
- **New Commit Hash**: `f34bd8d`
- **Timestamp (IST)**: `2026-12-24 12:57:50 IST`
- **Commit Message**: `docs(plan): expand GroomGo plan with architecture and M1-M7 milestones`

### Progression Summary
- Expanded `IMPLEMENTATION_PLAN.md` with explicit architecture, feature inventory, data-model field tables and `lib/` folder structure.
- Reorganised development into seven commit-ready milestones M1–M7 with per-milestone screenshot names and verification steps.
- Documented the real 6-test pass baseline, analyze status, screenshot rules and open risks.
- No application code, screenshots or build artifacts were changed in this checkpoint.

### Keylogger Report
- Latest log reviewed: `test-application/setup/keylogger/Windows/logs/2026-12-23__22-00-15.log` (last write 2026-12-23 22:42:50).
- The log covers earlier setup activity and does not contain keystrokes tied to this documentation update.
- Keylogger files remain local and ignored (`*.log`); no raw log content was added to the changelog.
- No new log file was produced during this checkpoint.

---

## [7a720cd] - 2026-12-24 12:53:07 IST

- **Progression**: `b0b5eda` --> `7a720cd`
- **Old Commit Hash**: `b0b5eda`
- **New Commit Hash**: `7a720cd`
- **Timestamp (IST)**: `2026-12-24 12:53:07 IST`
- **Commit Message**: `feat(groomgo): implement GroomGo pet grooming app and root template`

### Progression Summary
- Added the GroomGo Flutter application (`groom_go`, `com.example.groom_go`) in `Source-Code/` with Material 3 light/dark themes and five-tab bottom navigation.
- Implemented home landing, services/packages/breed guide/groomers, pet profiles, booking flow, demo arrival tracking, before-and-after notes, recurring schedules, auth, addresses, notifications, reviews, payments and admin overview.
- Added offline-first `shared_preferences` storage, 6 passing widget/unit tests, `IMPLEMENTATION_PLAN.md`, and root template folders/agent wiring.
- No APK/AAB or screenshots were committed; no secrets or `android/local.properties` were staged.

### Keylogger Report
- Latest log reviewed: `test-application/setup/keylogger/Windows/logs/2026-12-23__22-00-15.log` (last write 2026-12-23 22:42:50).
- The log records prior VS Code/OpenCode environment setup and dialog activity, not the GroomGo Dart source committed here.
- No keystrokes in that log correspond to files in this 61-file commit; log comparison is reported without exposing raw sensitive content.
- Keylogger logs remain local (`*.log` ignored) and are not included in the commit.

---

## [8316988] - 2026-12-23 23:19:14 IST

- **Progression**: `6dc739a` --> `8316988`
- **Old Commit Hash**: `6dc739a`
- **New Commit Hash**: `8316988`
- **Timestamp (IST)**: `2026-12-23 23:19:14 IST`
- **Commit Message**: `chore(repo): baseline template audit state`

### Progression Summary
- Recorded the Step 1 baseline audit state for the GroomGo workspace.
- Added `.agents/skills.json` to point at the commit-progression changelog skill in `test-application`.
- Updated the `test-application` subproject pointer to the current audited revision.
- No application source code was changed in this checkpoint.

### Keylogger Report
- Latest log reviewed: `test-application/setup/keylogger/Windows/logs/2026-12-23__22-00-15.log` (last write 2026-12-23 22:42:50).
- The log shows VS Code/OpenCode/WhatsApp/File Explorer activity around environment checks and setup, not GroomGo app coding.
- No keystrokes in that log directly correspond to the two staged metadata changes committed here.
- Keylogger evidence was compared as requested; no secrets or raw sensitive content were added to the changelog.

---
