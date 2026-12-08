# PR #48 — docs(server): add mobile-network tuning runbook

- **PR:** https://github.com/PowerPuffBoys1026/PowerPuffBoys-IS/pull/48
- **Status:** Open (to be approved)
- **Review progress (GitHub snapshot 2026-12-07):** No approvals yet (0 reviews).
- **Author:** Uttoh18
- **Branch:** `docs/backend-mobile-tuning-runbook` -> `main`
- **Head commit (inspected):** `14e013c543e9ae96be9a44444f3b6141fc36e114` (`docs(server): add mobile-network tuning runbook`)
- **Scope (actual diff):** 3 files, +41 / -2

## Non-redundant features / functions

1. **Mobile-network tuning runbook (server README)**
   - Adds `server/README.md` section **"Mobile-network tuning"** with copyable `.env` presets for:
     - Local demo, one phone on Wi-Fi (`REQUEST_TIMEOUT_MS=30000`, `AUTH_RATE_LIMIT_MAX=20`, `AUTH_RATE_LIMIT_WINDOW_MS=900000`)
     - Several phones behind one public IP / NAT (`AUTH_RATE_LIMIT_MAX=100`)
     - Slow/unstable Wi-Fi (`REQUEST_TIMEOUT_MS=60000`)
   - Documents trade-off: raising `AUTH_RATE_LIMIT_MAX` reduces brute-force protection; recommends restoring default after demo.
   - Adds troubleshooting for:
     - phone using `localhost` (wrong host) -> run `npm run mobile:config` / use Server settings
     - connection timeout / wrong LAN IP / Windows Firewall TCP 3000
     - `429` on login/register when devices share one public IP
     - slow Wi-Fi request cutoffs
     - Flutter Web on phone CORS origin (`CORS_ORIGIN` must include web origin)

2. **Run/stop doc cross-link**
   - `docs/run-and-stop.md` adds a pointer to `server/README.md#mobile-network-tuning` from the config reference.

3. **.env example clarification**
   - `server/.env.example` clarifies shared-public-IP NAT case and points to the README tuning section.

## Redundancy / conflict notes

- Doc/config-guidance only; no runtime code changes.
- Conceptually adjacent to PR #47 (HTTPS/mobile config) and PR #34 (LAN discovery/client settings), but this PR’s unique value is the **tuning presets + troubleshooting runbook**.
- Touches same docs/env files as #47 (`docs/run-and-stop.md`, `server/.env.example`, `server/README.md`) so merge order may require small conflict resolution.

## Verification / review checklist

- Validate the recommended values against actual server config keys (`REQUEST_TIMEOUT_MS`, `AUTH_RATE_LIMIT_MAX`, `AUTH_RATE_LIMIT_WINDOW_MS`).
- Confirm README anchor/link works (`#mobile-network-tuning`).
- Sanity-check troubleshooting steps against current client/server behavior.
