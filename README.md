# RegainID

> **Platform:** Android & Web (Flutter)  
> **Package ID:** `com.example.regainid`  
> **Latest Release:** `v1.0.0` (source implementation — build APK after installing Flutter SDK)  
> **Status:** Core MVP Complete

---

## Description

**RegainID** is an offline-first mobile application designed to help users calmly and safely recover locked, hacked, disabled, or 2FA-blocked online accounts. It replaces scattered help-center articles and guesswork with a guided 4-step recovery wizard covering 12+ major platforms (Google, Apple, Microsoft, Instagram, Facebook, WhatsApp, GitHub, LinkedIn, X, Amazon, PayPal, Discord) plus custom accounts.

Users select their platform, describe the lockout scenario, record non-sensitive proofs they still control (such as recovery email, phone, backup codes, or billing proof), and receive a tailored step-by-step checklist, estimated review timeline, and customizable appeal draft. All cases, checklist progress, notes, and theme preferences are stored locally via `SharedPreferences` — never passwords, PINs, or OTP codes.

---

## Key Features

- **Home Dashboard:** Overview of active recovery cases, urgent lockouts, overall progress percentage, quick-start category chips, and privacy reminder.
- **4-Step Recovery Wizard:** Searchable platform catalog with category filters, lockout reason selector, proof/urgency snapshot, and live checklist preview before saving.
- **Case Tracker & Filters:** Search and filter saved cases across `Needs action`, `In progress`, `Waiting review`, and `Recovered` statuses with quick status menu and delete confirmation.
- **Detailed Case Workspace (3 Tabs):**
  - **Steps:** Interactive checklist with critical-step tags, practical tips, estimated minutes, and copyable official domain/URL to prevent phishing.
  - **Appeal:** Auto-generated, editable support appeal draft tailored to the platform, reason, and proofs, with one-tap copy to clipboard.
  - **Notes:** Timestamped case timeline for recording ticket IDs, cooldown dates, and support updates.
- **Recovery Guide & Anti-Scam Playbook:** Searchable checklists, scam red-flag warnings, reusable appeal templates, theme switcher (System / Light / Dark), and local data reset/sample loader.
- **Privacy-First & Offline:** Zero network calls, no login required, and explicit warnings never to store real passwords or verification codes.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart (`^3.14.3`) |
| **UI & Design** | Material 3 (`material_ui`), Light / Dark / System themes |
| **State Management** | `ChangeNotifier` + `ListenableBuilder` |
| **Local Storage** | `shared_preferences` (JSON-encoded cases + theme mode) |
| **Testing** | `flutter_test` (unit + widget tests) |
| **Version Control** | Git, GitHub (`https://github.com/kavyabit26bscit-bv/regain.git`) |

---

## Project Structure

```text
.
├── Source-Code/
│   ├── lib/
│   │   ├── core/constants.dart
│   │   ├── data/
│   │   │   ├── platform_catalog.dart
│   │   │   └── recovery_templates.dart
│   │   ├── models/
│   │   │   ├── lock_reason.dart
│   │   │   ├── platform_template.dart
│   │   │   ├── recovery_case.dart
│   │   │   ├── recovery_note.dart
│   │   │   └── recovery_step.dart
│   │   ├── providers/regain_id_controller.dart
│   │   ├── routes/app_routes.dart
│   │   ├── screens/
│   │   │   ├── case_detail_screen.dart
│   │   │   ├── cases_screen.dart
│   │   │   ├── dashboard_screen.dart
│   │   │   ├── guide_screen.dart
│   │   │   └── recovery_wizard_screen.dart
│   │   ├── services/storage_service.dart
│   │   ├── theme/app_theme.dart
│   │   ├── utils/
│   │   │   ├── date_formatter.dart
│   │   │   └── id_generator.dart
│   │   ├── widgets/
│   │   │   ├── case_card.dart
│   │   │   ├── platform_avatar.dart
│   │   │   └── status_badge.dart
│   │   ├── app.dart
│   │   └── main.dart
│   ├── test/widget_test.dart
│   ├── android/
│   ├── web/
│   └── pubspec.yaml
├── apk/
├── assets/
├── IMPLEMENTATION_PLAN.md
├── CHANGELOG.md
└── README.md
```

---

## Getting Started

### Prerequisites
- Flutter SDK (matching Dart `^3.14.3` / `material_ui: ^1.14.0`)
- Android Studio & Android SDK (for Android builds)

### Run & Test
```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # Web preview
flutter run                             # Connected Android device/emulator
```

### Build Release APK
```powershell
cd Source-Code
flutter build apk --release
```

---

## Verification Status

> **Note:** Flutter SDK is not installed on the authoring environment, so `flutter analyze`, `flutter test`, and `flutter build apk --release` have **not yet been executed** locally. Run those commands after installing the Flutter SDK.

---

## Limitations & Future Scope

- Local-only storage (`SharedPreferences`); no cloud sync or backend authentication.
- Future enhancements: encrypted local backup/export, reminder notifications for cooldown timers, direct URL launcher integration, and localized recovery guides.
