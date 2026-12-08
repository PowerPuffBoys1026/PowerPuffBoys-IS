# Project PR Documentation (Non-Redundant Features & Functions)

This folder documents the **open, to-be-approved pull requests** in `PowerPuffBoys1026/PowerPuffBoys-IS` (local workspace: `PowerPuffBoys-ISv2`, branch `main` synced with `origin/main`).

## Scope & method

- **Scope:** Open PRs documented (non-redundant): #49, #48, #47, #46, #34, #31, #27. (PR #24, #32 excluded by request as redundant/not needed.)
- **Source of truth:** Actual PR metadata (GitHub API) and actual branch/commit diff content inspected from local git refs (`origin/*`).
- **Focus:** Non-redundant features/functions added by each PR (delta vs current `main`), plus explicit notes where a PR overlaps, duplicates, or conflicts with `main` or another PR.
- **Snapshot date:** 2026-12-07.

## Current `main` baseline (context)

- Node/Express + PostgreSQL API (`server/`), JWT auth, v2 web app in `server/public/`.
- Server features already on `main` include: auth, subjects, schedule, attendance, works, notes, dashboard, study sessions/stats, grades/GPA summary, attachments, recycle bin, profile settings; migrations `001`–`006` present.
- Flutter client on `main` covers core flows (login/register, dashboard, schedule, attendance, subjects, works, notes). It does **not** yet include the v2 client screens/states seen in PR #46 (grades/focus/profile/settings/recycle bin/more/note reader, etc.).
- Recent merged PRs for context: #51 (overdue assignments redesign), #33 (v2 UI/UX followups), #29 (mobile-ready backend).

## PR index (open / to be approved)

Review status below was read from GitHub PR reviews (snapshot 2026-12-07).

| PR | Review progress | Doc | Non-redundant delta (summary) | Redundancy / risk |
|---:|---|---|---|---|
| #49 | Open — **Approved** (RaymartCalasang, 1 review) | [PR-49-fix-db-routine-search-path.md](PR-49-fix-db-routine-search-path.md) | Adds migration `007` to pin routine `search_path` to `classmate, public, pg_temp`. | Branch name reused (`fix/v2-ui-ux-followups`, already merged as #33); PR contains only 1 new commit. |
| #48 | Open — no approvals (0 reviews) | [PR-48-mobile-network-tuning-runbook.md](PR-48-mobile-network-tuning-runbook.md) | Mobile-network tuning runbook (timeouts/rate-limit presets + troubleshooting). | Doc-only; overlaps conceptually with #47/#34 network docs but adds unique tuning guidance. |
| #47 | Open — no approvals (0 reviews) | [PR-47-https-mobile-config.md](PR-47-https-mobile-config.md) | HTTPS/LAN host support in mobile config (`API_SCHEME`/`API_HOST`/`HOST`) + docs/tests. | Touches same areas as #48 docs; complements #34 (client-side discovery) but is server/config-side. |
| #46 | Open — no approvals (0 reviews) | [PR-46-feature-android-v2.md](PR-46-feature-android-v2.md) | Large Android/v2 client bundle (new screens/models/states/widgets), Android build workflow, server model refactors + stored-procedure migration/docs. | **High overlap/conflict risk** with current `main` (main already has `005_stored_procedures.sql` and v2 server routes) and with #34 (Android/client config). |
| #34 | Open — **Approved** (RaymartCalasang, 1 review) | [PR-34-android-lan-auto-discovery.md](PR-34-android-lan-auto-discovery.md) | Flutter LAN API auto-discovery + persisted manual server override + Server Settings screen; APK workflow/icon assets. | Overlaps with #46 on Android/client files; narrower scope than #46. |
| #31 | Open — **Approved** (RaymartCalasang, 1 review) | [PR-31-security-policy.md](PR-31-security-policy.md) | Adds `SECURITY.md` policy template. | No code overlap; template placeholders remain. |
| #27 | Open — no approvals (0 reviews) | [PR-27-stored-procedure-backlog-mismatch.md](PR-27-stored-procedure-backlog-mismatch.md) | Actual diff adds `docs/BACKLOG.md` only. | **Scope mismatch:** title/body claim stored-procedure refactor/hardening, but diff does not contain that work (related work appears in #46 / on main). |

## Merged PR progress (separated per PR)

Individual merged PR docs are in [`merged-prs/`](merged-prs/) (one file per merged PR, generated from GitHub PR metadata).

Examples (latest): [PR #51](merged-prs/PR-51-feat-overdue-assignments-redesign.md), [PR #50](merged-prs/PR-50-fix-client-space-out-school-works-cards-and-split-due-label.md), [PR #33](merged-prs/PR-33-docs-record-mobile-ready-backend-milestone-integration-into-.md), [PR #29](merged-prs/PR-29-feature-mobile-ready-backend.md).

## Notes

- “Non-redundant” here means the PR adds something not already present on `main` in the same form, or provides a distinct delta. Where the PR is duplicated or conflicts, the PR doc calls it out explicitly.
- PRs with empty/template PR bodies were documented from file diffs/commits, not from PR description text.
- Review/merge progress is a GitHub snapshot (2026-12-07); re-check GitHub for live status before approval/merge decisions.
