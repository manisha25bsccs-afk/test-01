# GroomGo — Implementation Plan

## 1. Project Goal
**Statement:** An on-demand mobile pet-grooming service connecting pet owners with professional groomers who come home. Users can choose bath, haircut, nail trimming and tick treatment packages.

**Outcome:** Pet owners can book professional grooming at home without travel stress. They can select packages, track groomer arrival, view before-and-after photos and schedule recurring grooming based on their pet's breed.

## 2. Screens & Bottom Navigation
Material 3 `NavigationBar` with 5 destinations (`lib/main.dart`):

| # | Tab | Screens / responsibilities |
|---|---|---|
| 1 | **Home** | Welcome banner, pet grooming service categories, featured packages, home-grooming benefits, testimonials, footer. |
| 2 | **Services** | Tabbed: Services catalogue (Bath, Haircut & Styling, Nail Trimming, Tick & Flea Treatment, Ear Cleaning, Full Grooming Package), Packages, Breed Guide, Groomer Profiles. |
| 3 | **Bookings** | Tabbed: Upcoming, History, Recurring; booking creation flow (pet, package/custom services, date/time, address, groomer, payment, confirmation), arrival tracking sheet, before/after gallery, reviews, cancel/reschedule. |
| 4 | **My Pets** | Pet profile CRUD (name, photo/avatar, animal type, breed, age, weight, grooming notes) + breed-based grooming recommendations. |
| 5 | **Profile** | Registration/login/logout, saved addresses CRUD, notifications inbox, theme/notification/reminder settings, payment history, FAQs & support, demo admin overview. |

## 3. Features
- **Core (requested):** home landing, pet profiles, four+ grooming services, package selection, date/time booking with confirmation, booking status & arrival updates, before-and-after gallery, recurring schedules by breed.
- **Extended:** breed-specific coat-care/bathing advice, groomer profiles & automatic assignment, address book, in-app notifications, reminders, payment method selection (UPI / secure card checkout / cash on service; no raw card data stored), payment history, ratings & reviews, support FAQ, admin overview with role note.
- **Demo-safe external integrations:** arrival tracking is explicitly labelled "Demo tracking mode" (no fake live GPS); before/after panels show illustrative care notes pending a photo backend; admin and payments are local demo flows.

## 4. Architecture
- **Framework:** Flutter 3.50.4 / Dart 3.14.4, Material 3, Android + Web targets (`com.example.groom_go`).
- **State management:** single `AppState extends ChangeNotifier` with `AnimatedBuilder` at the app root; synchronous read API + async persisted mutations.
- **Offline-first storage:** `shared_preferences` JSON snapshot (`groomgo_state_v1`) holding pets, addresses, bookings, schedules, notifications, reviews, user profile and settings; app seeds demo data on first launch and works fully offline.
- **Catalog layer:** static `GroomCatalog` providing services, packages, groomers, breed advice, time slots, FAQs and testimonials.
- **Theme layer:** `GroomTheme.light()` / `GroomTheme.dark()` with pastel mint/peach/lavender palette, rounded cards, shared styles (`GroomColors`, `GroomSpacing`).
- **Navigation:** `IndexedStack` + `NavigationBar`, full-screen `BookingFlowScreen` route, `showModalBottomSheet` sheets for tracking/gallery/reviews/forms.
- **No backend credentials required**; no secrets or `android/local.properties` committed.

## 5. Data Models (`lib/models.dart`)
| Model | Key fields |
|---|---|
| `Pet` | id, name, animal (`dog`/`cat`/`other`), breed, ageYears, weightKg, avatarColor, notes; JSON round-trip |
| `GroomingService` | id, name, description, price, durationMinutes, icon, accent, suitableFor |
| `GroomingPackage` | id, name, tagline, serviceIds, price, durationMinutes, badge, `savingsFor()` |
| `Groomer` | id, name, role, experienceYears, rating, reviews, specializations, availableToday, avatarColor, bio |
| `SavedAddress` | id, label, house, street, city, state, postalCode, `full`; JSON round-trip |
| `Booking` | id, petId, packageId, serviceIds, date, timeSlot, address, groomerId, total, paymentMethod, `BookingStatus`, beforeNote, afterNote, rating, review; JSON round-trip |
| `RecurringSchedule` | id, petId, packageId, frequency, intervalDays, nextDate, paused; JSON round-trip |
| `AppNotification` | id, title, body, time, read; JSON round-trip |
| `BreedAdvice` | breed, coatCare, bathFrequency, suggestions |

## 6. Folder Structure (`lib/`)
```
lib/
  main.dart            # App entry, MaterialApp (light/dark), bottom navigation shell
  theme.dart           # Material 3 theme + brand palette, spacing, typography
  models.dart          # Domain models, enums, JSON serialisation
  catalog.dart         # Services, packages, groomers, breed advice, FAQs, testimonials
  app_state.dart       # Offline-first ChangeNotifier store (SharedPreferences)
  widgets.dart         # GroomLogo, SectionHeader, PetAvatar, StatusPill, InfoRow, EmptyState
  home_screen.dart     # Welcome/home landing
  services_screen.dart # Catalogue, packages, breed guide, groomers
  bookings_screen.dart # Booking flow, management, tracking, gallery, recurring, reviews
  pets_screen.dart     # Pet profile CRUD + breed advice
  profile_screen.dart  # Auth, addresses, settings, notifications, payments, support, admin
test/
  widget_test.dart     # Widget + unit tests
```

## 7. Milestones M1–M7

| Milestone | Delivers | Screenshot | Verification |
|---|---|---|---|
| **M1** | Flutter project init, Material 3 light/dark theme, branding, 5-tab bottom navigation, Home landing | `assets/screenshots/01-home.png` | `flutter analyze`, `flutter test` (branding + navigation) |
| **M2** | Services catalogue, package selection, groomer profiles, breed guide | `assets/screenshots/02-services.png` | `flutter analyze`, `flutter test` (catalog + pricing) |
| **M3** | Pet profile CRUD + breed-based grooming recommendations | `assets/screenshots/03-pets.png` | `flutter analyze`, `flutter test` (pet model + advice) |
| **M4** | Appointment booking flow, address selection, upcoming/history management | `assets/screenshots/04-booking.png` | `flutter analyze`, `flutter test` (full suite) |
| **M5** | Demo arrival tracking, notifications, before/after gallery, recurring schedules | `assets/screenshots/05-tracking.png` | `flutter analyze`, `flutter test` (full suite) |
| **M6** | Auth UI, settings, payment history, reviews, support FAQ, demo admin overview | `assets/screenshots/06-profile.png` | `flutter analyze`, `flutter test` (full suite) |
| **M7** | Offline-first verification, responsive/accessibility polish, final tests, screenshots, release APK/AAB + README | `assets/screenshots/07-final.png` | `flutter analyze`, `flutter test`, `flutter build apk --release`, `flutter build appbundle --release` |

## 8. Screenshot Plan
- Save genuine screenshots only (no fabricated/reused images) to `assets/screenshots/NN-short-name.png` in milestone order.
- Capture from the running app (`flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0`, or Chrome device) showing the new working state for each milestone.
- Reference each captured file in that checkpoint's `CHANGELOG.md` entry; if capture fails, write "screenshot not captured".

## 9. Test Plan
- **Current (`test/widget_test.dart`, verified real output `00:05 +6: All tests passed!`):**
  1. Dashboard renders GroomGo branding, services and `NavigationBar`.
  2. Bottom navigation switches across all five sections.
  3. Catalog contains all required services/packages/groomers.
  4. Package savings and custom/package totals calculate correctly.
  5. Breed advice covers dog and cat breeds.
  6. `Pet` JSON round-trip.
- **Planned additions (M4–M7):** booking creation and cancellation, tracking status advancement, recurring schedule pause/delete, auth validation, address CRUD, dark-mode toggle.
- **Analyze baseline (real):** 0 errors, 0 warnings; 11 info-level Flutter 3.50 `package:flutter/material.dart` deprecation notices pending `material_ui` migration.

## 10. Risks & Open Questions
- **Android SDK not configured** (`flutter doctor`: `[X] Unable to locate Android SDK`, `adb` missing) → blocks APK/AAB builds until installed/configured.
- **No backend/map/payment/photo APIs configured:** tracking, payments, photo uploads and admin are local/demo modes; no raw card data is stored.
- **Agent wiring mismatch:** root `opencode.json` and `.agents/skills.json` point at `test-application/setup/...` while root `setup/AGENTS.md` describes root `./setup/...` wiring.
- **Embedded repos:** `Common-Template/` has no `.gitmodules` mapping; `test-application` has dirty content.
- **Flutter 3.50 deprecation:** `material.dart` → `material_ui` migration deferred for API stability.

---
**Approval requested:** Review this M1–M7 plan and approve before further application code changes.

---

## 11. Delivered State (2026-12-24, supersedes earlier plan details)

- **Navigation:** exact five tabs — Home, Bookings, My Pets, Schedule, Profile. Services catalogue, breed guide and sample groomer portraits are reachable as routes/sheets from Home and Profile.
- **Package ID:** `com.groomgo.app` (`Source-Code/android/app/build.gradle.kts`).
- **Offline storage:** versioned JSON document store `LocalDatabase` (`schemaVersion = 2`, key `groomgo_local_db_v2`, v1 migration, serialized writes, corrupted-data quarantine) over `shared_preferences`.
- **Packages:** five configurable named packages (`basic-bath`, `full-grooming`, `nail-care`, `tick-treatment`, `premium-spa`) with legacy aliases.
- **Android build:** `compileSdk = 37`, core library desugaring enabled (`desugar_jdk_libs:2.1.5`), Android SDK at `%LOCALAPPDATA%\Android\Sdk`, Flutter uses Android Studio JBR (JDK 25) for Gradle/AGP lint.
- **Verification:** `flutter test` 28 passed; `flutter analyze` 0 errors/0 warnings + 18 info-level Flutter 3.50 deprecations; `flutter build web --release --no-wasm-dry-run` succeeded; `flutter build apk --release` (`app-release.apk`, 51.6MB, `apksigner verify` passed) and `flutter build appbundle --release` (`app-release.aab`, 51.1MB) succeeded; `flutter doctor -v` reports `[√] Android toolchain`.
- **Screenshots:** nine genuine web screenshots in `assets/screenshots/01-home.png` … `09-welcome.png`; details in root `README.md`.

