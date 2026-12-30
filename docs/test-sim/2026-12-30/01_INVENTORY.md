# Test and sim mode re-look, 2026-12-30: inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.0), as the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `c211435`.

- **Standard:** v2.153.1 (2026-12-30), read from the sibling `WowAddonStandards` checkout, clean and at
  `git ls-remote origin master` (`2a41941`).
- **LibKa0s:** v1.150.0. The only Sim call is `Sim.Sample("retail")` (Sim minors 9.3.14.9).
- **Clients:** retail (`roster_clients.py WhatGroup`), so one client column.
- **Earlier bundles:** `docs/test-sim/2026-12-26/` (nothing owed) and `docs/test-sim/2026-12-16/` (the last full
  matrix, 65 rows). The last release answer is `docs/automated-tests/20261226-134214/ANALYSIS.md`: *Current*.

## What changed since `2.2.0-release`

`git diff --stat 2.2.0-release HEAD`, outside `docs/`, `libs/`, `media/` and `tests/`:

| File | Change | On the popup or its samples? |
|---|---|---|
| `defaults/Profile.lua`, `settings/Panel.lua`, `settings/OptionsSetup.lua` | *Tool window scale* on General > Window (LibKa0s#167, #179) | No. It sizes the library's own windows; the popup keeps Master scale. |
| `defaults/TeleportSpells.lua` | Header comment only: re-checked against build 12.1.7.71586, no row changed | No |

## 1.1 What the addon draws

The 65 rows of `docs/test-sim/2026-12-16/02_COVERAGE.md` stand; no render path moved. One row is new:

| # | Row | Source |
|---|---|---|
| 66 | *Tool window scale* on the library's windows | `settings/Panel.lua` (`TOOL_SCALE`) |

No event-driven feature is new.

## 1.2 Inventory (groups A to H), before the fixes

- **A. Test mode.** One handler, the `state.testMode` row, driven by `/wg test`, the Master-controls checkbox, the
  launcher entry and the skin picker. Three samples in `core/TestPreview.lua`: default, `sparse`, `long`. All are
  literal tables, session-only, drawn through `shownInfo()` and `PopulateFields`. Combat ends the mode and refuses it.
- **B. Unlock preview.** None.
- **C. Simulator.** None. preview-mode, *The in-game simulator*, is a MAY.
- **D. One-shot previews.** `/wg test notify [sparse|long]` and the *Test notification* button, under the amber
  PREVIEW strip; the skin picker's preview.
- **E. Sample people.** The leader, from `Sim.Sample("retail")`. No person literal outside `tests/`.
- **F. Suites.** `test_testmode` (50 cases), `test_real_name`, `test_frame`, `test_notify`, `test_skin_picker`.
- **G. Smoke rows.** TEST-1 to TEST-19 and POPUP-1, all signed off.
- **H. Docs.** `docs/frame.md`, `docs/slash-dispatch.md`, `docs/scope.md`, `docs/module-map.md`, `docs/testing.md`,
  `docs/ARCHITECTURE.md`, `README.md`.

## 1.4 Game content

- Map 2805 (Windrunner Spire) and spell 1254400: in the seed re-checked today
  (`docs/seed-research/2026-12-30-retail/`), and `## Interface: 120107` is the Live Retail number.
- `activityID` 990001 is made up and never reaches a client read (`test_testmode`).

## 1.5 Secret values and combat

Unchanged. The teleport cooldown pair and the chat title are driven with `Kit.secret` (`test_frame`, `test_notify`).
Neither preview can show a combat-only state, because combat ends test mode.

## 1.7 The baseline

At `c211435`: `lua tests/run.lua` 1226 passed, 0 failed, 1 skipped; `luacheck .` 0 warnings / 0 errors in 82 files.
Green.
