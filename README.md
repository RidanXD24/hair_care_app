# Aura Hair Care (Flutter)

A mobile companion for a personalized, luxury-oriented hair care ritual: Dyson tool maintenance, product cabinet with expiry, and guided wash/styling steps aligned with hair type and goals.

## Project idea

Help users run **consistent, safe routines** (including filter care for Dyson Airwrap / Airstrait) while tracking a **consistency streak** and surfacing the right product suggestions from a curated database.

## Tech stack

- **Framework:** Flutter (Material 3)
- **Back end / sync:** Firebase Auth, Cloud Firestore
- **Local / structured data:** `sqflite`, `shared_preferences` (as used elsewhere in the project)
- **Notifications:** `flutter_local_notifications` (e.g. product expiry reminders)

## Main features

- **Authentication** — sign in / register (email), password reset.
- **Profile** — name, hair type, Dyson inventory, ritual depth, scalp goal.
- **Home ritual** — wash-day flow, styling choice, “Power of One” (single serum or oil for Ultimate depth), Dyson filter health, maintenance tips.
- **Cabinet** — mark owned and favorite products, set expiry, expiry dashboard and reminders.
- **Consistency streak** — updates when a routine is completed; must complete at least once every **4 calendar days** to grow the chain (see in-app info dialog).

## Project layout (key paths)

- `lib/main.dart` — app entry, Firebase init, auth gate.
- `lib/views/` — screens (home, cabinet, auth, etc.).
- `lib/ritual_recommendation.dart` — **testable** recommendation and streak rules (favorites / cabinet / random, Power-of-One pool, 4-day streak).
- `lib/services/` — Firestore profile & cabinet, auth, notifications.
- `lib/product_database.dart` — curated [Product] catalog.

## Tests and analysis

- **Unit tests (business logic):** `flutter test test/ritual_recommendation_test.dart`
- **Widget smoke test:** `flutter test test/widget_test.dart`
- **Static analysis:** `flutter analyze`

Recommended before submission: run all three and capture results for your report.

## Run locally

1. Install [Flutter](https://docs.flutter.dev/) and a device/emulator.
2. `flutter pub get`
3. Ensure Firebase `google-services` / iOS config matches your project (see `lib/firebase_options.dart`).
4. `flutter run`

---

© 2026 Aura Hair Care by Ridan. All rights reserved.
