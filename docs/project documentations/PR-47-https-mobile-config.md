# PR #47 — feat(server): support HTTPS addresses in mobile config

- **PR:** https://github.com/PowerPuffBoys1026/PowerPuffBoys-IS/pull/47
- **Status:** Open (to be approved)
- **Review progress (GitHub snapshot 2026-12-07):** No approvals yet (0 reviews).
- **Author:** Uttoh18
- **Branch:** `feat/backend-https-lan` -> `main`
- **Head commit (inspected):** `1704f9995163de69e6ecfa73f546ed978b675def` (`feat(server): support HTTPS addresses in mobile config`)
- **Scope (actual diff):** 7 files, +250 / -33

## Non-redundant features / functions

1. **Mobile config supports HTTPS / explicit host (`server/scripts/mobile-config.js`)**
   - Loads `server/.env` via `dotenv`.
   - Adds `API_SCHEME` support (`http` default, `https` when TLS proxy fronts API); validates allowed values.
   - Adds `API_HOST` support (bare host uses `PORT`; accepts full `https://...` URL/tunnel; preserves `/api` suffix handling).
   - Builds client-facing API base URL from scheme+host+port instead of LAN IP only.
   - Prints scheme/host-aware guidance: health URL, `flutter run --dart-define=API_BASE_URL=...`, CORS guidance, and phone CA-trust steps for HTTPS/local CA setups.
   - Keeps local-dev HTTP default with explicit warning.

2. **Server bind host config (`HOST`)**
   - `server/.env.example` adds `HOST` (default `0.0.0.0`; recommends `127.0.0.1` when TLS reverse proxy terminates HTTPS in front of API).
   - `server/src/config.js` / `server/src/index.js` wiring supports binding to configured host (per diff summary).

3. **HTTPS deployment/LAN documentation**
   - `server/README.md` adds **HTTPS setup**: reverse-proxy TLS model, deployment guidance (`API_SCHEME=https`, `API_HOST=api.example.com`), LAN testing with `mkcert` + Caddy example, phone CA install steps (Android/iOS), and notes about self-signed cert trust / Android release cleartext policy.
   - `docs/run-and-stop.md` updated for scheme-aware mobile config output, HTTPS LAN/deployment section, and cleartext-dev warning.

4. **Automated tests for scheme/host handling**
   - `server/test/mobile-config.test.js` expanded (+66/-1) to cover scheme/host handling.

## Redundancy / conflict notes

- Complements PR #34 (client-side LAN discovery/settings) by improving server-side address/config output for HTTP/HTTPS environments; does not implement client discovery itself.
- Overlaps doc/config touchpoints with PR #48 (`docs/run-and-stop.md`, `server/.env.example`, `server/README.md`); merge conflict likely but content is complementary.
- PR author notes verification in commit message: `npm test 43/43` and `npm run smoke 64/64` (not re-run in this documentation pass).

## Verification / review checklist

- Run `npm test` and `npm run smoke` in `server/`.
- Run `npm run mobile:config` with default `.env` (HTTP) and with `API_SCHEME=https` + `API_HOST` set.
- Confirm printed URL/health URL/CORS origin are correct for both LAN IP and hostname/tunnel cases.
- Confirm `HOST=127.0.0.1` bind works behind a local reverse proxy.
