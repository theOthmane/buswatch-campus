# BusWatch Campus — Git split guide (simple English)

This folder splits the finished app into 3 parts so each member can work from his
own PC and push to his own branch. The code is **not** rewritten. Each member only
copies his own files.

```
split/
├── GUIDE.md                 (this file — do not commit it)
├── base/                    (shared files — already committed to main by the owner)
├── member-1-ui-home/        (Member 1 — branch feat/ui-home)
├── member-2-eta-sqlite/     (Member 2 — branch feat/eta-sqlite)
└── member-3-report-form/    (Member 3 — branch feat/report-form)
```

`base/` holds the files every branch needs: `pubspec.yaml`, `pubspec.lock`,
`analysis_options.yaml`, `.gitignore`, `android/`, `web/` (including the SQLite
WASM files needed to run in Chrome), and a `README.md` skeleton. The owner
commits these to `main` **first**, before any member starts. Members do not copy
`base/` again — it is already on `main`.

## Rules (read once)

1. Copy **only your own folder**. Never copy another member's files.
2. Keep the exact paths, e.g. `lib/screens/home_screen.dart` stays at
   `lib/screens/home_screen.dart`.
3. Do not edit the code in this split. It is a copy job only.
4. Do not commit the `split/` folder itself. It lives outside the Git repo.
5. Do not push to `main`. Push only to your own branch and open a Pull Request.

## Step 1 — clone and create your branch

Do this once, from your own PC:

```bash
git clone https://github.com/theOthmane/buswatch-campus.git
cd buswatch-campus
git checkout main
git pull
```

Then create your branch:

| Member | Command |
|---|---|
| 1 | `git checkout -b feat/ui-home` |
| 2 | `git checkout -b feat/eta-sqlite` |
| 3 | `git checkout -b feat/report-form` |

## Step 2 — copy your folder's files into the project

Set `SPLIT` to the path of the folder the owner gave you, then run the two copy
commands for your member. These work in Git Bash / macOS / Linux. On Windows
PowerShell, use `Copy-Item -Recurse -Force` instead of `cp -R`.

### Member 1 — feat/ui-home

```bash
SPLIT="C:/path/to/split/member-1-ui-home"
cp -R "$SPLIT/lib/." "lib/"
cp -R "$SPLIT/test/." "test/"
```

### Member 2 — feat/eta-sqlite

```bash
SPLIT="C:/path/to/split/member-2-eta-sqlite"
cp -R "$SPLIT/lib/." "lib/"
cp -R "$SPLIT/test/." "test/"
```

### Member 3 — feat/report-form

```bash
SPLIT="C:/path/to/split/member-3-report-form"
cp -R "$SPLIT/lib/." "lib/"
cp -R "$SPLIT/test/." "test/"
```

## Step 3 — commit in several small commits

Use clear messages. Do **not** make one big commit.

### Member 1 — feat/ui-home

```bash
git add lib/main.dart lib/theme/app_colors.dart
git commit -m "Add app entry point and theme colors"

git add lib/screens/home_screen.dart lib/screens/home_tab.dart lib/screens/lines_tab.dart
git commit -m "Add home shell and navigation tabs"

git add lib/services/line_search.dart lib/widgets/line_card.dart lib/widgets/report_card.dart lib/widgets/section_title.dart lib/widgets/error_state.dart
git commit -m "Add home widgets: search, line list, recent reports"

git add test/search_test.dart
git commit -m "Add search tests"
```

### Member 2 — feat/eta-sqlite

```bash
git add lib/models
git commit -m "Add data models"

git add lib/data/db_helper.dart lib/data/bus_repository.dart
git commit -m "Add SQLite helper and repository"

git add lib/data/demo_seeder.dart
git commit -m "Add demo seed data"

git add lib/services/eta_calculator.dart
git commit -m "Add ETA calculator"

git add lib/screens/line_detail_screen.dart lib/widgets/line_route_header.dart lib/widgets/next_bus_card.dart lib/widgets/last_position_card.dart lib/widgets/stop_timeline_item.dart
git commit -m "Add line detail screen and ETA widgets"

git add test/models_test.dart test/repository_test.dart test/demo_seeder_test.dart test/eta_calculator_test.dart test/test_database.dart
git commit -m "Add data, seeder and ETA tests"
```

### Member 3 — feat/report-form

```bash
git add lib/screens/add_report_screen.dart
git commit -m "Add report form screen"

git add lib/widgets/crowd_chip.dart lib/widgets/status_badge.dart
git commit -m "Add status and crowd level chips"

git add lib/widgets/center_message.dart lib/widgets/report_choice_fields.dart lib/widgets/report_form_fields.dart lib/widgets/report_form_parts.dart
git commit -m "Add report form field widgets"

git add test/anti_spam_test.dart
git commit -m "Add anti-spam tests"
```

## Step 4 — push and open a Pull Request

Replace `<branch>` with your branch name.

```bash
git push -u origin <branch>
```

Then on GitHub open a **Pull Request into `main`**.

## Step 5 — after merging (everyone)

The owner merges in this order:

1. **base** — first commit on `main`, already done by the owner.
2. **feat/eta-sqlite** (Member 2).
3. **feat/ui-home** (Member 1).
4. **feat/report-form** (Member 3).

Why this order: `main.dart` and the report form import the models, data layer and
ETA calculator from Member 2. Merging Member 2 first keeps `main` usable at each
step.

After **each** merge, and again after the final merge, run on `main`:

```bash
git checkout main
git pull
flutter pub get
flutter test
```

Expected at the end: **32 tests, all passed**. The full `flutter analyze` and
`flutter build apk --release` checks only work once all three parts are on `main`
(before that, some imports point to files another member still owns).

## File ownership — every `lib/` and `test/` file, exactly once

Verified: 30 files in `lib/`, 7 files in `test/` = 37 files. Each appears in
exactly one member folder; no file is missing or duplicated.

| File | Owner |
|---|---|
| `lib/main.dart` | Member 1 |
| `lib/theme/app_colors.dart` | Member 1 |
| `lib/screens/home_screen.dart` | Member 1 |
| `lib/screens/home_tab.dart` | Member 1 |
| `lib/screens/lines_tab.dart` | Member 1 |
| `lib/services/line_search.dart` | Member 1 |
| `lib/widgets/line_card.dart` | Member 1 |
| `lib/widgets/report_card.dart` | Member 1 |
| `lib/widgets/section_title.dart` | Member 1 |
| `lib/widgets/error_state.dart` | Member 1 |
| `test/search_test.dart` | Member 1 |
| `lib/models/bus_line.dart` | Member 2 |
| `lib/models/bus_stop.dart` | Member 2 |
| `lib/models/report.dart` | Member 2 |
| `lib/models/report_entry.dart` | Member 2 |
| `lib/data/db_helper.dart` | Member 2 |
| `lib/data/demo_seeder.dart` | Member 2 |
| `lib/data/bus_repository.dart` | Member 2 |
| `lib/services/eta_calculator.dart` | Member 2 |
| `lib/screens/line_detail_screen.dart` | Member 2 |
| `lib/widgets/line_route_header.dart` | Member 2 |
| `lib/widgets/next_bus_card.dart` | Member 2 |
| `lib/widgets/last_position_card.dart` | Member 2 |
| `lib/widgets/stop_timeline_item.dart` | Member 2 |
| `test/models_test.dart` | Member 2 |
| `test/repository_test.dart` | Member 2 |
| `test/demo_seeder_test.dart` | Member 2 |
| `test/eta_calculator_test.dart` | Member 2 |
| `test/test_database.dart` | Member 2 |
| `lib/screens/add_report_screen.dart` | Member 3 |
| `lib/widgets/center_message.dart` | Member 3 |
| `lib/widgets/crowd_chip.dart` | Member 3 |
| `lib/widgets/status_badge.dart` | Member 3 |
| `lib/widgets/report_choice_fields.dart` | Member 3 |
| `lib/widgets/report_form_fields.dart` | Member 3 |
| `lib/widgets/report_form_parts.dart` | Member 3 |
| `test/anti_spam_test.dart` | Member 3 |

Notes on files not named in the original part list:

- `lib/models/report_entry.dart` -> Member 2 (all of `lib/models/`).
- `lib/services/line_search.dart` + `test/search_test.dart` -> Member 1 (it backs
  the search bar on both tabs). `eta_calculator.dart` stays with Member 2.
- `lib/screens/lines_tab.dart`, `section_title.dart`, `error_state.dart` -> Member 1
  (shell / shared UI). `error_state.dart` is also used by Member 2's detail screen,
  but it is owned once, by Member 1.
- `center_message.dart` -> Member 3 (used by the report form).
- `crowd_chip.dart` and `status_badge.dart` -> Member 3 (status / crowd chips),
  also used by Member 1's report card and Member 2's detail widgets.
- `pubspec.lock` is in `base/` in addition to the listed shared files so all three
  PCs resolve the same package versions. Remove it if you prefer to regenerate it.
- Web support was added after the split: `sqflite_common_ffi_web` is a dependency,
  `main.dart` (Member 1) sets `databaseFactoryFfiWeb` when `kIsWeb`, and
  `web/sqlite3.wasm` + `web/sqflite_sw.js` come from
  `dart run sqflite_common_ffi_web:setup`. They are in `base/`. Mobile behaviour
  is unchanged.
- `android/local.properties` is machine-specific and git-ignored, so it is **not**
  included in `base/`. Flutter recreates it on `flutter pub get`.

## Common problems

- `flutter test` fails on your own branch with "file not found": normal — another
  member owns that file. Test again after the merges.
- `git push` says "no upstream branch": use `git push -u origin <branch>` exactly.
- Accidentally copied another member's file: delete it from your project, `git add`
  the deletion is not needed if the file was never committed, then commit only yours.
