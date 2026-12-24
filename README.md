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

These require a configured Android SDK (`ANDROID_HOME` / `flutter config --android-sdk`). On this machine the Android SDK is not installed (`flutter doctor`: `[X] Unable to locate Android SDK`), so APK/AAB builds and device installation could not be verified. No APK/AAB artifact is bundled or claimed as verified.

## Verification (2026-12-24, real command output)

- `flutter pub get` → `Got dependencies!`
- `flutter analyze` → 0 errors, 0 warnings; 18 info-level Flutter 3.50 `package:flutter/material.dart` deprecation notices (exit code 1 due to infos).
- `flutter test` → `00:20 +23: All tests passed!` (dashboard/navigation, catalog/prices/aliases, breed advice, pet/photo models, offline persistence across restarts, tracking stages, reminder deduplication, booking validation/confirmation, photo gallery, schedule screen, onboarding and auth flows).
- `flutter build web --release --no-wasm-dry-run` → `√ Built build\web` (106.0s); serving `build/web` returned `HTTP 200` with `<title>GroomGo</title>`.
- `flutter build apk --release` / `flutter build appbundle --release` → failed: `[!] No Android SDK found. Try setting the ANDROID_HOME environment variable.` (exit code 1).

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
