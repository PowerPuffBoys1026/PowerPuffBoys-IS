# PR #49 — fix(db): include classmate schema in routine search_path

- **PR:** https://github.com/PowerPuffBoys1026/PowerPuffBoys-IS/pull/49
- **Status:** Open (to be approved)
- **Review progress (GitHub snapshot 2026-12-07):** Approved by RaymartCalasang (1 review); no changes requested.
- **Author:** Uttoh18
- **Branch:** `fix/v2-ui-ux-followups` -> `main`
- **Head commit (inspected):** `7ef59208dd45ec8c6da4f593bec1a2f96dec66f5` (`fix(db): include classmate schema in routine search_path`)
- **Scope (actual diff):** 2 files, +30 / -0

## Non-redundant features / functions

1. **Migration `007_fix_routine_search_path.sql` (new)**
   - Adds `server/migrations/007_fix_routine_search_path.sql`.
   - Pins routine `search_path` to `classmate, public, pg_temp` (instead of only `public, pg_temp`) for routines created by migration `005`:
     - `get_attendance_summary(integer, numeric)`
     - `get_dashboard_classes(integer, smallint)`
     - `get_due_soon_works(integer, date, integer)`
     - `mark_attendance(integer, integer, integer, date, text, text, integer, boolean)`
     - `set_work_status(integer, integer, text, integer)`
   - Purpose (from migration comment): fixes `relation "subjects" does not exist` (SQLSTATE 42P01) when app tables live in the `classmate` schema but routines were pinned to `public`.
   - Idempotent (`ALTER ... SET search_path` can be re-applied safely).

2. **Database doc update**
   - Updates `docs/database.md` migration table to include `007_fix_routine_search_path.sql`.

## Why this matters (function/behavior)

- Makes stored-procedure-backed reads/writes work in deployments that use the `classmate` schema (matching the DB default search path) without removing the safety of a pinned search path.

## Redundancy / conflict notes

- The branch name `fix/v2-ui-ux-followups` was previously merged via PR #33, but this PR’s actual delta is only commit `7ef5920` (not already on `main` at scan time).
- `main` currently has migrations up to `006_mobile_query_indexes.sql`; `007` is not present on `main`.
- No overlap with #48/#47/#34/#32/#31/#24. Related to stored-procedure work in #46/#27 only in the sense that it fixes routine search-path behavior.

## Verification / review checklist

- Apply migrations on a DB where tables are in `classmate` schema and confirm the 5 routines execute without `42P01`.
- Re-apply migration to confirm idempotency.
- Confirm no routine behavior changes beyond name resolution/search path.
