# GroomGo

On-demand home pet-grooming app built with Flutter (Material 3). Pet owners choose bath, haircut, nail care, tick treatment and spa packages; professional groomers arrive at home. Data is stored offline on the device — no backend, map, payment or photo API is required.

## Navigation

Exactly five bottom navigation destinations in `Source-Code/lib/main.dart`:

| Tab | What it provides |
|---|---|
| **Home** | Welcome banner, pet cards, quick actions, upcoming appointment, promotions, service preview |
| **Bookings** | Upcoming/history, validated multi-step booking flow, details, cancel/reschedule, demo arrival tracking, before/after photos and reviews |
| **My Pets** | Pet CRUD (dogs/cats/other, breed, age, weight, gender, portrait/photo, preferences, allergies, special instructions) and care history |
| **Schedule** | Breed-based grooming recommendations, recurring plans and reminders |
| **Profile** | Auth, saved addresses, settings, in-app notifications, photo gallery, services catalogue, payment history, support and demo admin overview |

Catalogue, breed guide and clearly labelled sample groomer portraits are reachable from Home → "All services" and Profile → "Services & packages".

## Packages

Five configurable packages in `Source-Code/lib/catalog.dart`: **Basic Bath**, **Full Grooming**, **Nail Care**, **Tick Treatment**, **Premium Spa**. Prices can be edited in Profile → Services & packages; legacy IDs (`fresh-bath`, `complete-care`, `tick-shield`, `pamper-day`) are aliased so previously saved bookings continue to load.

## Demo-safe boundaries

- **Arrival tracking** is an explicitly labelled schematic demo map (`DEMO MAP · NOT LIVE GPS`), with a button to advance assigned → on the way → in progress → completed. No live GPS or map service is connected.
- **Groomer profiles** use generated portrait PNGs and are labelled **Sample profile** (`@groomgo.example`, sample phone numbers).
- **Payments, before/after sample photos and admin overview** are local demo flows; no raw card data is stored.
- **Reminders** use in-app notifications as the source of truth plus best-effort device-local notifications (`flutter_local_notifications` + `timezone`); on web, in-app notifications remain authoritative.
- **Offline persistence** uses a versioned JSON document store (`Source-Code/lib/local_db.dart`, `schemaVersion = 2`) over `shared_preferences`, with v1 migration, a serialized write queue and corrupted-data quarantine. `android/local.properties` and secrets are never committed.

## Run locally

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter test
flutter analyze
flutter build web --release --no-wasm-dry-run
```

Android package ID: `com.groomgo.app`. Release commands:

```powershell
flutter build apk --release
flutter build appbundle --release
```

These require a configured Android SDK (`ANDROID_HOME` / `flutter config --android-sdk`) and are verified on this machine. Release builds use the debug signing config as a fallback, so they are suitable for local testing but **not** for Play Store distribution. No APK/AAB binary is committed.

## Verification (2026-12-24, real command output)

- `flutter pub get` → `Got dependencies!`
- `flutter analyze` → 0 errors, 0 warnings; 18 info-level Flutter 3.50 `package:flutter/material.dart` deprecation notices (exit code 1 due to infos).
- `flutter test` → `00:22 +28: All tests passed!` (dashboard/navigation, catalog/prices/aliases, breed advice, pet/photo models, offline persistence across restarts, v1→v2 `LocalDatabase` migration, corrupted-data quarantine, pet/address CRUD, reschedule/cancel/reviews, tracking stages, reminder deduplication, booking validation/confirmation, photo gallery, schedule screen, notification init, onboarding and auth flows).
- `flutter build web --release --no-wasm-dry-run` → `√ Built build\web` (6.8s incremental after the earlier full 106.0s build); serving `build/web` returned `HTTP 200` with `<title>GroomGo</title>`.
- `flutter build apk --release` → `√ Built build\app\outputs\flutter-apk\app-release.apk (51.6MB)`; `apksigner verify` passed (debug signer), `aapt dump badging` confirmed `com.groomgo.app`, `application-label:'GroomGo'`, `minSdk 24`, `targetSdk 36`, `compileSdk 37`, `POST_NOTIFICATIONS`, ABIs `arm64-v8a`, `armeabi-v7a`, `x86_64`.
- `flutter build appbundle --release` → `√ Built build\app\outputs\bundle\release\app-release.aab (51.1MB)`.
- `flutter doctor -v` → `[√] Flutter 3.50.4 / Dart 3.14.4`, `[√] Windows`, `[√] Android toolchain (SDK 36.0.0, JBR 25.0.4.1, all licences accepted)`, `[√] Chrome`, `[√] Connected device (3 available)`; `[X] Visual Studio` (Windows desktop only, not needed for Android/web).

## Android SDK setup & APK generation (completed on this machine)

1. **JDK 17 installed** — Eclipse Temurin `17.0.21.1+2` at `C:\Users\Dell\AppData\Local\Programs\Eclipse Adoptium\jdk-17.0.21.1+2`; `JAVA_HOME` and System `PATH` configured (JDK 17 `bin` ahead of the old Oracle Java 8 entries). `keytool` resolves.
2. **Android SDK installed** via Google `cmdline-tools` (no Android Studio GUI needed) at `%LOCALAPPDATA%\Android\Sdk` with `platform-tools 37.0.3`, `platforms;android-36`, `platforms;android-37.0`, `build-tools;36.0.0`, `ndk;28.2.13676358`, `cmake;3.22.1`; all licences accepted (`flutter doctor --android-licenses`).
3. **Flutter configured**:
   ```powershell
   flutter config --android-sdk "$env:LOCALAPPDATA\Android\Sdk"
   flutter config --jdk-dir="C:\Program Files\Android\Android Studio\jbr"
   ```
   Android Studio's JBR (OpenJDK 25.0.4.1) is used for Gradle because AGP 9 lint calls `List.removeLast()` (Java 21+ API) and crashes under JDK 17. Optionally set `ANDROID_HOME` to the SDK path and add `%ANDROID_HOME%\platform-tools` to `PATH` for `adb`.
4. **Gradle config** (`Source-Code/android/app/build.gradle.kts`): `compileSdk = 37` (required by `flutter_local_notifications 23.2.0` and `androidx.core 1.19.0`), `isCoreLibraryDesugaringEnabled = true`, and `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")`; `sourceCompatibility`/`targetCompatibility`/Kotlin `jvmTarget` remain Java 17.
5. **Build the release APK**:
   ```powershell
   cd Source-Code
   flutter pub get
   flutter build apk --release
   ```
   Output: `Source-Code\build\app\outputs\flutter-apk\app-release.apk`.

### Remaining optional steps (device install / store distribution)

- **Install on a device** — enable Developer Options → USB Debugging on an Android phone, connect via USB and accept the RSA prompt (`adb devices`), or start an emulator; then `flutter install` or `adb install -r build\app\outputs\flutter-apk\app-release.apk`.
- **Sign properly for Play Store** — generate a keystore with `keytool -genkey -v -keystore "$env:LOCALAPPDATA\Android\groomgo-release.jks" -alias groomgo -keyalg RSA -keysize 2048 -validity 10000`, add ignored `Source-Code\android\keystore.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) and wire `signingConfigs.release` in `build.gradle.kts`; then run `flutter build appbundle --release`. Never commit the `.jks` or properties file.
- **Copy the verified APK** into `apk/` (template contract) only after confirming it installs; do not commit binaries without approval.

## Genuine screenshots

Captured from the running release web build at 430×900 (Chrome headless via CDP, no fabricated images):

1. [`assets/screenshots/01-home.png`](assets/screenshots/01-home.png) — Home dashboard
2. [`assets/screenshots/02-onboarding.png`](assets/screenshots/02-onboarding.png) — Onboarding
3. [`assets/screenshots/03-bookings.png`](assets/screenshots/03-bookings.png) — Bookings
4. [`assets/screenshots/04-my-pets.png`](assets/screenshots/04-my-pets.png) — My Pets
5. [`assets/screenshots/05-schedule.png`](assets/screenshots/05-schedule.png) — Schedule
6. [`assets/screenshots/06-profile.png`](assets/screenshots/06-profile.png) — Profile
7. [`assets/screenshots/07-tracking.png`](assets/screenshots/07-tracking.png) — Demo arrival tracking
8. [`assets/screenshots/08-photos.png`](assets/screenshots/08-photos.png) — Before/after photo gallery
9. [`assets/screenshots/09-welcome.png`](assets/screenshots/09-welcome.png) — Welcome / auth entry

See `CHANGELOG.md` for the commit progression history and `IMPLEMENTATION_PLAN.md` for the original plan.
