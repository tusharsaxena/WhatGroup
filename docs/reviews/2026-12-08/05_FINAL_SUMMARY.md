# WhatGroup review 2026-12-08 — final summary (written assuming every check in 03 passed)

## Headline

This cycle closes the last geometry path on the group popup that ignored combat: dragging the title
bar mid-fight is now refused like resizing and scaling already were, and the test mock can finally
see that class of protected call. It also stops a solo roster tick from throwing away the details of
an application still in flight, retires a 5-second poll the skin notice ran through every fight, and
tidies text: a stale complexity comment, a doc sentence the code contradicted, untranslatable usage
lines, a preview that showed the player's live role instead of the sample's, and a window-position
restore that trusted corrupt SavedVariables.

## Counts

`Critical fixed: 0, High fixed: 1, Medium fixed: 3, Low fixed: 6`

Deferred: none. (If S-01 showed the client permits the drag, F-001 was withdrawn rather than fixed and
High fixed reads 0.)

## Changes by theme

### A — combat geometry (F-001, F-002; C-01, C-02)
- **What changed:** the title-bar drag refuses under lockdown with a debug line; the mock records
  `StartMoving`/`SetPoint`/`SetSize`/`SetScale` on a protected subtree in combat.
- **Why it mattered:** the popup parents a secure teleport button; moving it in combat is protected
  work, and the suite could not see it.
- **Files:** `modules/FrameLayout.lua`, `tests/wow_mock.lua`, `tests/test_testmode.lua`,
  `tests/test_frame.lua`, `docs/frame.md`, `docs/smoke-tests.md`.

### B — capture lifetime (F-003; C-03)
- **What changed:** captures are wiped on the group-leave edge; a solo tick drops only a stranded
  `pendingInfo` with nothing outstanding.
- **Why it mattered:** zoning while an application was pending could lose the offered roles and the
  apply-time map, emptying the Role and Teleport rows.
- **Files:** `core/WhatGroup.lua`, `tests/test_lifecycle.lua`.

### C — first-run skin deferral (F-004; C-04)
- **What changed:** the notice's `C_Timer.After` retry is gone; the existing combat-end queue replays it.
- **Why it mattered:** a second deferral mechanism, polling in combat and uncancellable by the stand-down.
- **Files:** `core/SkinSetup.lua`, `tests/test_skin_picker.lua`.

### D — text, docs, hardening (F-005..F-010; C-05..C-09)
- **What changed:** CCN comment corrected; `docs/frame.md` soft-hide sentence fixed; live slash usage
  lines routed through `NS.L`; `/wg help` names `/wg debug diagnostics`; previews render the sample's
  role; `NS.Windows.Restore` validates the stored point.
- **Files:** `core/WhatGroup.lua`, `docs/frame.md`, `settings/Slash.lua`, `core/DebugLogSetup.lua`,
  `locales/enUS.lua`, `core/Labels.lua`, `core/TestPreview.lua`, `tests/test_labels.lua`,
  `core/Util.lua`, `tests/test_util.lua`.

## API / behavior changes

- Dragging the popup in combat no longer moves it (and no longer errors).
- `/wg test notify` / Test mode show the sample's Damage role regardless of the player's group role.
- `/wg help`'s debug row names `/wg debug diagnostics`.
- A corrupt saved popup position is discarded on first build.
- No new commands, settings, config keys or SavedVariables paths.

## Saved-variable / migration notes

None. No schema bump (`NS.SCHEMA_VERSION` stays 2). C-08 may clear an invalid
`db.global.windows.popup` at runtime; that is a repair, not a migration.

## Deprecated-API migrations

None.

## Performance impact

No perf-tagged change touches a measured scenario (C-04 removes an in-combat timer that no offline
scenario covers). Section otherwise omitted.

## Test and complexity movement

- Pass count: **1149 → 1156** (+7: C-01, C-02, C-03 ×2, C-04, C-07, C-08), skipped 1 unchanged.
- `docs/test-cases.md` and the README `[tests]` badge moved in each commit that added a case.
- Watch list (`docs/automated-tests/RESULTS.md`): already stale before this cycle (newest bundle
  `20261104-042405`, 73 commits behind). `modules/FrameLayout.lua` and `core/WhatGroup.lua` grow by a
  few lines; no file is expected to cross a band. Confirmed by the next release's regeneration.

## Known follow-ups

- The WHA-Z01 residual (body and teleport button catch clicks while soft-hidden) stays on its
  register trigger: a separate secure holder frame.
- Re-vendor to the current LibKa0s tag when the collection sweep reaches WhatGroup (LootHistory and
  TradeCraft are already ahead; per-file minors keep that split safe).

## Verification evidence

`docs/reviews/2026-12-08/03_SMOKE_TESTS.md` with its sign-off table completed; the commit range on
`feat/2026-12-08-collection-sweep` implementing T1-1..T4-4.

## Suggested commit message / PR description

```
WhatGroup: review 2026-12-08 fixes (F-001..F-010)

- Refuse the popup's title-bar drag in combat; the popup parents a secure
  button, as size/scale/re-anchor already refuse (F-001). The mock now
  records geometry on a protected subtree in combat (F-002).
- Wipe captures on the group-leave edge, not on every solo roster tick,
  so an outstanding application keeps its roles and map (F-003).
- Drop the skin notice's in-combat C_Timer poll; the combat-end queue
  replays it (F-004).
- Correct a stale CCN comment and a docs/frame.md sentence (F-005, F-006);
  route slash usage text through NS.L and name /wg debug diagnostics in
  help (F-007, F-010); previews render the sample's role (F-008);
  validate a restored window point (F-009).

Tests: 1149 -> 1156; docs/test-cases.md and the badge moved with each case.
```
