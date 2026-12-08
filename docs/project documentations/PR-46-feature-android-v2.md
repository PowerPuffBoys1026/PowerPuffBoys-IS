# PR #46 — Feature/android v2 (large bundle)

- **PR:** https://github.com/PowerPuffBoys1026/PowerPuffBoys-IS/pull/46
- **Status:** Open (to be approved)
- **Review progress (GitHub snapshot 2026-12-07):** No approvals yet (0 reviews).
- **Author:** Uttoh18
- **Branch:** `feature/android-v2` -> `main`
- **Scope (actual diff):** 82 files, +10663 / -1334 (large multi-area bundle)

## Non-redundant features / functions (by area)

### A. Android build / packaging
- Adds `.github/workflows/android-build.yml` (Android build workflow).
- Updates Android config: `client/android/app/build.gradle.kts`, `AndroidManifest.xml`, `gradle.properties`.
- Plugin registrant updates (macOS/Windows) and `pubspec.yaml` / `pubspec.lock` dependency updates.

### B. Flutter client v2 feature expansion (main client delta)
**New screens**
- `auth_layout.dart` — shared auth layout.
- `focus_screen.dart` — focus/study timer flow (client side).
- `grades_screen.dart` — grades/GPA UI.
- `more_screen.dart` — hub for profile/attendance/subjects/notes/recycle bin/settings/logout.
- `note_reader_screen.dart` — note reading view.
- `profile_screen.dart` — profile screen.
- `recycle_bin_screen.dart` — recycle bin UI.
- `settings_screen.dart` — settings UI.

**Major screen rewrites/updates**
- Reworks `login_screen.dart`, `register_screen.dart`, `dashboard_screen.dart`, `schedule_screen.dart`, `attendance_screen.dart`, `subjects_screen.dart`, `works_screen.dart`, `notes_screen.dart`, `note_editor_screen.dart`, `home_shell.dart`.

**New/updated client data & state**
- New models: `attachment.dart`, `grade.dart`, `json.dart`, `recycle_bin_item.dart`, `study_session.dart`; updates to existing models.
- New states: `grades_state.dart`, `settings_state.dart`, `study_state.dart`, `theme_state.dart`; updates to `app_state.dart`, `auth_state.dart`, `notes_state.dart`, `token_store.dart`.
- Expanded API layer: large `api/api.dart` and `api_client.dart` changes.

**New UI components / styling**
- New widgets: `widgets/v2_kit.dart`, `widgets/attachments_panel.dart`.
- Theme overhaul (`theme.dart`) and `animated_glass_background.dart` update.
- `utils/format.dart` additions.

**Client tests**
- Adds `client/test/v2_models_test.dart` (318 lines); updates `client/test/format_test.dart`.

### C. Server-side changes included in this PR
- Refactors server models to stored-routine based access (per diff): `attendance.model.js`, `dashboard.model.js`, `note.model.js`, `schedule.model.js`, `subject.model.js`, `user.model.js`, `work.model.js`.
- Updates routes/services: `routes/attachments.js`, `routes/grades.js`, `routes/study.js`, `services/attachments.js`, `services/attendance.js`, `services/recycle_bin.js`, `seed.js`, `scripts/smoke.js`, `test/api.test.js`.
- Adds `server/migrations/005_stored_procedures.sql` (+847).

### D. Project documentation included in this PR
- Adds: `docs/ANDROID.md`, `docs/ANDROID_PHASE1.md`, `docs/ANDROID_PHASE2.md`, `docs/ANDROID_PHASE3.md`, `docs/BACKLOG.md`, `docs/TODO.md`, `docs/STORED_PROCEDURES.md`, `docs/PR_stored-procedures-security.md`.

## Redundancy / conflict notes (important)

- **High overlap with current `main`:** `main` already contains `server/migrations/005_stored_procedures.sql` and v2 server routes/services (study/grades/attachments/recycle bin). This PR also carries stored-procedure migration/model-refactor changes, so merging risks duplicate/conflicting server-side work.
- **High overlap with PR #34:** both touch Android/client config and core client files (`api.dart`, `api_client.dart`, `config.dart`, `main.dart`, multiple screens). PR #34 adds LAN auto-discovery + Server Settings (`server_config.dart` / server settings screen) which are not present in PR #46; PR #46 adds a much broader v2 client surface. These need reconciliation (not merge-as-is in parallel).
- **Workflow overlap:** PR #46 adds `android-build.yml`; PR #34 adds `android-apk.yml` (different workflow files/names).
- **Bundle size/review risk:** single PR mixes client UI, Android packaging, server refactor, DB migration, and docs. Review/approval should be split or at least validated area-by-area.
- **Net effect vs main:** the truly non-redundant value is primarily the **Flutter v2 client expansion + Android packaging/docs**; server stored-procedure pieces require careful diffing against `main` to avoid regression/duplication.

## Verification / review checklist

- Rebase onto latest `main` and re-check server-side diff after rebase (especially migration 005 and model/service refactors).
- Flutter: `flutter pub get`, `flutter analyze`, `flutter test` (including new `v2_models_test.dart`).
- Android: build debug/release APK; verify login, dashboard, schedule, attendance, works, notes, grades, focus/study, profile/settings, attachments, recycle bin.
- Server: `npm test`, `npm run smoke`; confirm migration order 001–007 compatibility (and coordinate with PR #49).
- Confirm no secrets/keystore material committed; confirm workflow permissions/secrets are appropriate.
