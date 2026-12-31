# RegainID — Implementation Plan

## Goal
Build **RegainID**, an offline-first Flutter mobile app (`com.example.regainid`) that helps users recover locked, hacked, disabled, or 2FA-blocked accounts using guided recovery checklists, customizable support appeal drafts, official domain safeguards, and local case tracking.

## Screens & Bottom Navigation
1. **Home (`DashboardScreen`)** — Active/urgent metrics, hero CTA, category quick-start chips, active cases preview, privacy notice.
2. **Recover (`RecoveryWizardScreen`)** — 4-step wizard: Platform Selection → Lock Reason → Account Snapshot & Proofs → Review & Create.
3. **Cases (`CasesScreen`)** — Searchable, status-filterable list of recovery cases with quick status actions and delete confirmation.
4. **Guide (`GuideScreen`)** — Searchable playbook checklists, anti-scam warnings, copyable appeal templates, theme switcher, and local data management.
5. **Case Detail (`CaseDetailScreen`)** — Pushed detail view with `Steps`, `Appeal`, and `Notes` tabs plus status switcher and official URL copy.

## Data Model & Local Persistence
- `PlatformTemplate` (12 major services + custom fallback)
- `LockReason` enum (6 common lockout scenarios)
- `RecoveryStep`, `RecoveryNote`, `RecoveryCase` with JSON serialization
- `StorageService` backed by `SharedPreferences` (offline-first, seeds 2 clearly labeled sample cases on first launch)
- Privacy boundary: never collect or store passwords, OTP codes, PINs, or backup keys.

## Theme
- Material 3 (`material_ui`), deep teal-sapphire seed `#0F5C6E`, semantic success/warning/danger/info accents
- Light, Dark, and System theme modes persisted locally

## Verification Checklist
- Run `flutter pub get`
- Run `flutter analyze` (expect 0 errors)
- Run `flutter test` (unit tests for models/templates/controller + widget test for app shell)
- Run `flutter build apk --release` (once Flutter SDK is installed locally)
