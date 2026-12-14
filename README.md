# Bukal

**Love yourself. Honor your elders. Cherish life.**

Bukal (Tagalog for *spring*, a source that never runs dry) is a Flutter mobile app that helps
young people practice three everyday habits: **self-love**, **respect for elders**, and
**gratitude for life**. Everything the user writes is stored locally on the device.

Final project for **PC16 - Mobile Development with Lab**.

## Features

| Module | What you can do |
| --- | --- |
| **Home** | See a daily affirmation, tick a 5-item self-care checklist (saved per day), read a daily tip about respecting elders, get a gratitude prompt, and view quick stats. |
| **Self-Love Journal** | Create, read, update and delete entries with a title, mood and text. Search by keyword, filter by mood, swipe to delete (with undo), and get writing prompts. |
| **Elders & Respect** | Add, edit and delete elders (lolo, lola, parents, teachers...). Log acts of respect (mano po, visit, call, help, listen, meal, gift) with a date and note, and view each elder's history. |
| **Gratitude Wall** | Add, edit and delete gratitude notes, grouped into categories, with filtering. |
| **Learn & Reflect** | Short, practical lessons on self-love, honoring elders and appreciating life. |
| **Settings** | Change your name, read about the app, erase all data. |

## Tech stack

- Flutter (Material 3) and Dart
- `provider` for state management
- `shared_preferences` for local storage (data kept as JSON)
- `flutter_test` for unit and widget tests

## Project structure

```
lib/
  main.dart                 app entry, theme and Provider setup
  theme.dart                colours, ThemeData, shared text-field style
  models/                   JournalEntry, Elder, RespectAct, GratitudeItem
  services/storage_service.dart   reads/writes JSON with shared_preferences
  providers/app_state.dart  ChangeNotifier holding all app data (CRUD methods)
  data/content.dart         affirmations, tips, prompts and lessons
  utils/date_utils.dart     date formatting helpers
  widgets/common.dart       SoftCard, EmptyState, confirmDelete, ...
  screens/                  splash, onboarding, home shell + 5 tabs, forms, settings
assets/images/bukal_logo.png
test/                       unit and widget tests
```

## How to run

You need the [Flutter SDK](https://docs.flutter.dev/get-started/install) and an Android emulator,
an iOS simulator, or a physical phone with USB debugging turned on.

```bash
# 1. Get the code
git clone <this-repository-url>
cd bukal

# 2. Create the platform folders (android/, ios/, web/ ...) that are not stored in this repo
flutter create . --project-name bukal

# 3. Install packages
flutter pub get

# 4. Check that everything is fine
flutter analyze
flutter test

# 5. Run on a connected device or emulator
flutter devices
flutter run
```

To build an Android installer: `flutter build apk --release`
(the file appears in `build/app/outputs/flutter-apk/app-release.apk`).

## Design

The high-fidelity UI/UX prototype for the app's screens is in Figma.
Figma link: *(add your link here)*

## Notes

- No passwords, API keys or private credentials are used or stored in this repository.
- Bukal is a self-reflection tool and not a substitute for professional care.
