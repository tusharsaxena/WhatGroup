# Test and sim mode re-look, 2026-12-26: the fix list

Phase 2a. Retail only.

**Coverage now:** 4 focus rows (what changed since `2.1.0-release`): 2 drawn by test mode or the one-shot preview, 0
gaps, 2 not applicable. The sample data, the skin picker's preview table, the teleport seed and the Interface line are
unchanged since the 2026-12-16 re-look, and nothing the release changed is a display element the sample would need to
carry. **WhatGroup needs nothing for this release:** the next `/dev-copilot:bump-version` Step 1b answer can be
*Current*, citing this bundle's inventory as the files reviewed.

## P1: wrong or unsafe

None.

## P2: player-visible gaps

None.

## P3: depth

None new.

## Deferred carry-overs

Carried from `docs/test-sim/2026-12-16/03_FIX_LIST.md`, each an old `K`-only state on a path this release did not
touch, still the owner's to rule on:

| ID | Gap | Kind | Files | Effort |
|---|---|---|---|---|
| TS-1 (2026-12-16 TS2-4) | Leader nil (row 18): `/wg test sparse` could show *Leader Unknown* | data in the `sparse` sample | `core/TestPreview.lua`, `tests/test_testmode.lua`; TEST-15 amended | S |
| TS-2 (2026-12-16 TS2-5) | Derived Type other than Dungeon (row 16a): a held `raid` state word | a held **state** word | `core/TestPreview.lua`, `settings/Slash.lua`, `locales/enUS.lua`; a new TEST row | M |
| TS-3 (2026-12-16 TS2-6) | Playstyle from the server string (row 23) in the `long` sample | data in the `long` sample | `core/TestPreview.lua`; TEST-17 amended | S |

## Side findings (reported, left alone)

- **2026-12-16 SF2-1 (TEST-13's blank Result)** is carried as recorded there; this run never fills a Result.

## Upstream items

None.

## Open decisions

| # | Decision | Recommendation |
|---|---|---|
| D1 | Take any deferred carry-over (TS-1 to TS-3) into this release? | No: unchanged older paths, each already `K`-covered; nothing in this release touched them. |

## Rulings (2026-12-26)

Lead's judgement under the owner's go-ahead (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/TEST_SIM_RULINGS.md): Nothing proposed; Step 1b Current, citing this bundle.
