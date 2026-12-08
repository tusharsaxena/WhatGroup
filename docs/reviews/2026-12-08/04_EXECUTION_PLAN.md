# WhatGroup review 2026-12-08 — execution plan

Branch: `feat/2026-12-08-collection-sweep` (or the owner's chosen branch; versioning-git). No version
bump, no tag, no push without an explicit instruction.

## Milestones

### M0 — evidence (human, in-client)

- **T0-1** (owner): run S-01 against the current build. **Done when:** the outcome for F-001 is
  recorded in `03_SMOKE_TESTS.md`'s sign-off. If the move succeeds without error, drop C-01 and scope
  C-02 to `Show`/`Hide` plus whatever S-01 shows blocked.

### M1 — combat geometry (F-001, F-002)

- **T1-1** lua-refactorer — C-01 — `modules/FrameLayout.lua`, `tests/test_testmode.lua`,
  `docs/frame.md`, `docs/smoke-tests.md` (COMBAT-15).
- **T1-2** test-author — C-02 — `tests/wow_mock.lua`, `tests/test_frame.lua`.
- **Done when:** both new cases green, `luacheck` 0/0, `docs/test-cases.md` regenerated and badge moved.

### M2 — capture lifetime (F-003)

- **T2-1** lua-refactorer — C-03 — `core/WhatGroup.lua`, `tests/test_lifecycle.lua`.
- **Done when:** two new cases green with `-- red under:` comments; inventory and badge moved.

### M3 — skin-notice deferral (F-004)

- **T3-1** lua-refactorer — C-04 — `core/SkinSetup.lua`, `tests/test_skin_picker.lua`.
- **Done when:** new case green; `grep -n 'C_Timer' core/SkinSetup.lua` returns nothing.

### M4 — text, docs, small hardening (F-005..F-010)

- **T4-1** ux-cleanup — C-05 — `core/WhatGroup.lua` (comment), `docs/frame.md`.
- **T4-2** ux-cleanup — C-06 + C-09 — `settings/Slash.lua`, `core/DebugLogSetup.lua`, `locales/enUS.lua`.
- **T4-3** lua-refactorer — C-07 — `core/Labels.lua`, `core/TestPreview.lua`, `tests/test_labels.lua`.
- **T4-4** lua-refactorer — C-08 — `core/Util.lua`, `tests/test_util.lua`.
- **Done when:** full suite green; inventory/badge at the final count (1156 if every change lands).

No upstream milestone: no `[upstream]` finding was raised.

## Critical path / concurrency map

- `docs/frame.md`: T1-1 and T4-1 → **serialize** (T1-1 first).
- `core/WhatGroup.lua`: T2-1 and T4-1 → **serialize** (T2-1 first; T4-1 is a comment at `:1117`).
- `docs/test-cases.md` + `README.md` badge: touched by T1-1, T1-2, T2-1, T3-1, T4-3, T4-4 →
  **serialize the regeneration**; each task regenerates after rebasing on the previous one.
- `settings/Slash.lua` / `locales/enUS.lua`: T4-2 only.
- **Parallelizable** (disjoint source files, inventory aside): T1-2, T3-1, T4-2, T4-3, T4-4.

## Checkpoints

1. After M0 — owner confirms F-001's status before any M1 code.
2. After M1 — re-run COMBAT-13/14 plus S-02 in-client.
3. After M2 — S-03 with a real application (needs live LFG).
4. Before commit of M4 — full headless gate: `lua tests/run.lua`, `ka0s-bounded luacheck .`,
   `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`.

## Commit strategy (one per task)

- `fix(frame): refuse the popup drag in combat (F-001)`
- `test(mock): record geometry on a protected subtree in combat (F-002)`
- `fix(capture): wipe on the group-leave edge, keep outstanding applications (F-003)`
- `fix(skin): drop the in-combat notice poll; the combat-end queue replays it (F-004)`
- `docs: correct the CCN comment and the soft-hide drag sentence (F-005, F-006)`
- `fix(slash): route usage text through NS.L; name /wg debug diagnostics (F-007, F-010)`
- `fix(labels): previews render their own role (F-008)`
- `fix(util): validate a restored window point (F-009)`

Each commit that adds a case carries the regenerated `docs/test-cases.md` and the README badge.
