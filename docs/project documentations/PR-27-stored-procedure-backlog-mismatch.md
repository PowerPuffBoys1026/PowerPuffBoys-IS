# PR #27 — refactor(db): enforce stored-procedure data access… (scope mismatch)

- **PR:** https://github.com/PowerPuffBoys1026/PowerPuffBoys-IS/pull/27
- **Status:** Open (to be approved)
- **Review progress (GitHub snapshot 2026-12-07):** No approvals yet (0 reviews).
- **Author:** NickBayer1026
- **Branch:** `NickBayer1026-ToDo` -> `main`
- **Head commit (inspected):** `182212f...` (`refactor(db): enforce stored-procedure data access and harden against SQL injection`)
- **Scope (actual diff):** 1 file, +48 / -0

## Non-redundant features / functions (actual)

1. **Adds `docs/BACKLOG.md`**
   - Introduces a backlog tracker with “How to use”, To Do / In Progress / Blocked / Done / Ideas sections.
   - Includes backlog items (BL-001..BL-012) covering migration 005 smoke test, PR merge order, test updates, seed verification, v2/recycle-bin test coverage, security review of routines/privileges, Flutter compatibility check, CORS/LAN hardening, API docs, CI, attachment hardening, and performance/index review.
   - “Done” section records prior v2 UI/UX integration and stored-procedure refactor work.

## Stated but NOT present in this PR diff

- PR title/body claim “enforce stored-procedure data access and harden against SQL injection” and mention migration `server/migrations/005_stored_procedures.sql` and model refactors.
- The inspected diff contains **only** `docs/BACKLOG.md`; it does **not** include migration 005 or server model/route refactors.

## Redundancy / conflict notes

- **High scope mismatch (important):** do not approve as a stored-procedure/security refactor based on title alone.
- Related stored-procedure artifacts exist elsewhere: `server/migrations/005_stored_procedures.sql` is already present on `main`, and PR #46 also includes stored-procedure migration/model-refactor changes. This PR’s actual unique contribution is the backlog document only.
- Recommend clarifying intent: either retitle/scope this PR to “docs: add backlog”, or update the branch to include the intended code changes.

## Verification / review checklist

- Confirm intended scope with author/reviewer.
- If kept as docs-only PR, review `docs/BACKLOG.md` links/branch names for staleness.
- If intended as security refactor PR, require the actual migration/model code changes in the diff before approval.
