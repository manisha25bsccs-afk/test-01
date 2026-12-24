# GroomGo — Implementation Plan

## Project Goal
An on-demand mobile pet-grooming service connecting pet owners with professional groomers who come home. Pet owners can choose bath, haircut, nail trimming and tick treatment packages, track groomer arrival, view before-and-after photos and schedule recurring grooming based on their pet's breed — without travel stress.

## App Screens & Bottom Navigation
Bottom navigation (5 destinations, Material 3 `NavigationBar`):
1. **Home** — welcome banner, service categories, featured packages, benefits, testimonials, footer.
2. **Services** — tabs for Services catalogue, Packages, Breed Guide, Groomers.
3. **Bookings** — upcoming / history / recurring tabs, booking creation flow, demo arrival tracking, before-and-after gallery, reviews.
4. **My Pets** — multiple pet profiles (name, animal type, breed, age, weight, photo/avatar, notes) with breed-based grooming advice.
5. **Profile** — auth (register/login/logout), saved addresses, notifications, theme & reminder settings, payment history, support FAQ, demo admin overview.

## Data Model & Offline-First Storage
- `Pet`, `GroomingService`, `GroomingPackage`, `Groomer`, `SavedAddress`, `Booking`, `RecurringSchedule`, `AppNotification`, `BreedAdvice` in `lib/models.dart`.
- Offline-first local persistence via `shared_preferences` (JSON snapshot in `AppState`) so pets, bookings, addresses, schedules, reviews and settings survive restarts with no network.
- Demo tracking is explicitly labelled (no fake live GPS); before/after panels show illustrative care notes pending a photo backend.

## Theme & Design System
- Material 3 light and dark themes (`GroomTheme.light()` / `GroomTheme.dark()`) with pastel mint, peach and lavender accents, rounded cards, consistent spacing and typography.
- Reusable branding: `GroomLogo`, `SectionHeader`, `PetAvatar`, `StatusPill`, `InfoRow`, `EmptyState`.

## Folder Structure for `lib/`
```
lib/
  main.dart            # Entry point, MaterialApp, theme mode, bottom navigation shell
  theme.dart           # Material 3 light/dark themes, colors, spacing
  models.dart          # Domain models + JSON serialisation
  catalog.dart         # Services, packages, groomers, breed advice, FAQ, test data
  app_state.dart       # Offline-first ChangeNotifier store
  widgets.dart         # Shared UI components and formatting helpers
  home_screen.dart     # Landing / welcome / packages / benefits / testimonials
  services_screen.dart # Services, packages, breed guide, groomer profiles
  bookings_screen.dart # Booking flow, management, tracking, gallery, schedules
  pets_screen.dart     # Pet profile CRUD + breed recommendations
  profile_screen.dart  # Auth, addresses, settings, notifications, payments, support, admin
```

## Six Development Milestones (M1–M6)
| Milestone | Delivers | Screenshot | Verification at milestone |
|---|---|---|---|
| M1 | Flutter project initialization, theme, branding, bottom navigation, landing/home | `01-home.png` | `flutter analyze` (0 errors/warnings), `flutter test` (branding + navigation widget tests) |
| M2 | Services, packages, groomers, pet profiles, breed guide | `02-services.png`, `03-pets.png` | `flutter analyze`, `flutter test` (catalog, pricing, breed advice, pet JSON tests) |
| M3 | Booking flow, addresses, booking management | `04-booking.png` | `flutter analyze`, `flutter test` (full suite + booking flow widget test) |
| M4 | Demo arrival tracking, notifications, before/after gallery, recurring schedules | `05-tracking.png` | `flutter analyze`, `flutter test` (full suite + tracking/schedule tests) |
| M5 | Auth, settings, payment history, reviews, support, demo admin overview | `06-profile.png` | `flutter analyze`, `flutter test` (full suite + profile/settings tests) |
| M6 | Offline-first verification, responsive/a11y polish, tests, release artifacts | final verification | `flutter analyze`, `flutter test`, `flutter build apk --release`, `flutter build appbundle --release` |

## Verification Summary
- `flutter analyze` — 0 errors, 0 warnings (Flutter 3.50 reports SDK-level `material.dart` deprecation infos).
- `flutter test` — widget and unit tests covering branding, navigation, catalog, package pricing, breed advice and pet serialisation.
- Local web run: `flutter run -d web-server --web-port=8080 --web-hostname=0.0.0.0` (http://localhost:8080).
- Release build: `flutter build apk --release` and `flutter build appbundle --release` (requires Android SDK configured).

## Risks & Open Questions
- Android SDK must be installed and accepted (`flutter doctor` Android toolchain `[√]`) before APK/AAB builds.
- No backend/map/payment credentials configured: tracking, payments, before/after photo upload and admin are local/demo modes; no raw card details are stored.
- Flutter 3.50 deprecates `package:flutter/material.dart` in favour of `package:material_ui/material_ui.dart`; migration is deferred until API stability is confirmed.
