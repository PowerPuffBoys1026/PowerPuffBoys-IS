# PR #34 — fix: auto-detect LAN API address on Android

- **PR:** https://github.com/PowerPuffBoys1026/PowerPuffBoys-IS/pull/34
- **Status:** Open (to be approved)
- **Review progress (GitHub snapshot 2026-12-07):** Approved by RaymartCalasang (1 review); no changes requested.
- **Author:** clarkcadiente24-rgb
- **Branch:** `fix/android-lan-auto-discovery` -> `main`
- **Scope (actual diff):** 27 files, +656 / -105

## Non-redundant features / functions

1. **Runtime server address resolution (`client/lib/services/server_config.dart`)**
   - Resolves API base URL at startup (instead of hard-coded LAN IP).
   - Resolution order: saved manual override -> (debug only) cached last discovered LAN address -> (debug only) fresh LAN probe discovery -> build-time fallback (`AppConfig.apiBaseUrl`).
   - Release behavior is conservative: does not silently connect to a probed host; uses build default until user saves an address in Server settings.
   - Persists values in `SharedPreferences` (`classmate_api_base_url`, `classmate_api_last_discovered`).
   - `normalizeBaseUrl(...)` accepts inputs like `192.168.x.x:3000`, `http://...`, or URLs already containing `/api`; normalizes to `<scheme>://host/api`.
   - LAN discovery probes `GET /api/health` across device LAN subnet hosts in parallel batches (short timeout), skipping the device’s own IP.
   - `isReachable(...)` for manual address testing.

2. **Platform LAN address helpers**
   - Adds `client/lib/services/server_addresses_io.dart` and `server_addresses_fallback.dart` (conditional import) to enumerate device LAN IPv4 candidates / generate subnet hosts.

3. **Server Settings screen (`client/lib/screens/server_settings_screen.dart`)**
   - New UI to view/edit API base URL, test connection, auto-detect server, save override, and reset to build default.
   - Uses `ServerConfig` + updates `Api.baseUrl` in app state.
   - User-facing guidance: phone/PC must be on same Wi-Fi; release builds require manual confirm/save.

4. **Client API/config integration**
   - `client/lib/api/api.dart`, `client/lib/api/api_client.dart`, `client/lib/config.dart`, `client/lib/main.dart` updated to use resolved/configurable base URL.
   - Connection/error handling surfaces active base URL (per PR body/changed files).
   - Screens updated to pass/show server context where needed (`login`, `dashboard`, `home_shell`, etc.).

5. **Android release/distribution support**
   - Adds `.github/workflows/android-apk.yml` (Android release APK CI workflow).
   - Updates launcher icons (`mipmap-*`), adds `media/AppIcon.png`.

6. **Docs / tests / project artifact**
   - `docs/run-and-stop.md` updated (+33/-13) for LAN/server-address workflow.
   - Adds `client/test/server_config_test.dart` (59 lines).
   - Adds `PROJECT PROPOSAL.txt` at repo root.

## Redundancy / conflict notes

- **Overlaps with PR #46** on Android/client files (`client/lib/api/*`, `config.dart`, `main.dart`, several screens, Android resources/workflow area). PR #46 is much larger and also includes an Android build workflow (`android-build.yml` appears in PR #34; PR #46 has `android-build.yml` too) — merge conflict likely.
- Unique value vs #46: focused LAN auto-discovery + persisted manual server override + explicit Server Settings UX and release-safe behavior.
- `PROJECT PROPOSAL.txt` at repo root may be redundant with existing proposal docs under `docs/` (confirm intended location).
- Complements PR #47 (server-side HTTPS/mobile-config output); different layer.

## Verification / review checklist

- Run `flutter test` (at least `client/test/server_config_test.dart`).
- On Android device/emulator: verify auto-detect (debug), manual save/test/reset, and error message shows active base URL.
- Confirm release behavior does not silently switch to discovered host without user confirmation.
- Confirm APK workflow triggers/builds as intended.
