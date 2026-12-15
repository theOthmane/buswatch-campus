# BusWatch Campus

Collaborative university bus tracking app (Flutter / Dart) — EST Nador.

> **TODO (fix 11 — not done yet):** finish this README before the final delivery.
> Required sections below are placeholders. Fill them in with real content.

## 1. Description

TODO: short description of the app and the problem it solves.

## 2. Team and roles

TODO: who did what (this also feeds the "qui a fait quoi" table in the report).

| Member | Part | Branch |
|---|---|---|
| Member 1 | UI / Home | `feat/ui-home` |
| Member 2 | ETA / SQLite | `feat/eta-sqlite` |
| Member 3 | Report form / anti-spam | `feat/report-form` |

## 3. Packages

TODO: list the packages and why each is used (sqflite, path, intl, material_ui,
sqflite_common_ffi, etc.).

## 4. Run and build

```bash
flutter pub get
flutter run -d chrome --web-port 8080   # browser demo (SQLite via WASM)
flutter run                            # Android emulator / device
flutter test
flutter build apk --release
```

APK output: `build/app/outputs/flutter-apk/app-release.apk`

## 5. Architecture

TODO: describe UI -> repository/service -> SQLite. No screen imports the DB helper
directly; `main.dart` opens the database and injects `BusRepository`.

## 6. ETA rules

TODO: describe stop travel times, `Passé` labels, HH:mm labels, and the 30-minute
freshness limit for reports.

## 7. Anti-spam rules

TODO: describe the 2-minute cooldown per line and the friendly error / retry.

---

BusWatch Campus — academic project, EST Nador.
