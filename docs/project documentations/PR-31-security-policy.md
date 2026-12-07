# PR #31 — Create SECURITY.md for security policy

- **PR:** https://github.com/PowerPuffBoys1026/PowerPuffBoys-IS/pull/31
- **Status:** Open (to be approved)
- **Review progress (GitHub snapshot 2026-12-07):** Approved by RaymartCalasang (1 review); no changes requested.
- **Author:** NickBayer1026
- **Branch:** `NickBayer1026-SecurityMD-NR` -> `main`
- **Head commit (inspected):** `d4c5e365c71e48fe67fa6aa2c9ce89d463f7324d`
- **Scope (actual diff):** 1 file, +21 / -0

## Non-redundant features / functions

1. **Adds `SECURITY.md`**
   - Adds a security policy skeleton with sections for supported versions and vulnerability reporting.
   - Includes a sample supported-version table (5.1.x/5.0.x/4.0.x/<4.0) and placeholder reporting instructions.

## Redundancy / conflict notes

- No code/feature overlap.
- **Template placeholders remain** (example versions and generic reporting text do not match ClassMate’s actual versioning/process). Should be customized before merge.

## Verification / review checklist

- Replace supported-version table with actual project versions/branches.
- Define real vulnerability reporting channel, response SLA, and disclosure expectations.
- Ensure no sensitive reporting details are published unintentionally.
