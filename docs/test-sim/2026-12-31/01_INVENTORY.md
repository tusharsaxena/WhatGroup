# Test and sim mode re-look, 2026-12-31: inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.1.1), as the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `da646e4`.

- **Standard:** v2.153.1 (2026-12-30), read from the sibling `WowAddonStandards` checkout, clean and at
  `git ls-remote origin master` (`2a41941`). `preview-mode` has not changed since the 2026-12-30 bundle.
- **LibKa0s:** v1.151.0. Its Sim files did not change from v1.150.0, and the only Sim call is still
  `Sim.Sample("retail")`.
- **Clients:** retail, so one client column.
- **Earlier bundles:** `docs/test-sim/2026-12-30/` (three rows, all landed) and `docs/test-sim/2026-12-16/` (the last
  full matrix). The last release answer is `docs/automated-tests/20261226-134214/ANALYSIS.md`: *Current*.

## What changed since the 2026-12-30 bundle

| Commit | Change | On the popup, the chat summary or the samples? |
|---|---|---|
| `cd0ae94` | LibKa0s v1.151.0, the save box; `reloadProfile` drops unsaved settings text | No. The addon has no text row |
| `5657b15` | `/wg test` and the other feature verbs print the performance-capture line under the `perf` hold | A refusal line. Nothing in the addon takes that hold today |
| `6465b1f` | *Group* checkbox (`notify.showGroup`, on by default) | Yes. It drops one line of the chat summary |
| `ef5fbef` | The Notifications tab's words | No. Panel text only |
| `d20d125` | Debug lines and report rows; an open the gate declines no longer logs `popup shown` | Debug output only |

`075aaf1`, `789ca3c`, `e579a93`, `94d678d`, `c1c418f` and `3669780` touch tests, comments, docs and a seed ruling.
`core/TestPreview.lua` and `defaults/TeleportSpells.lua` did not change.

## 1.1 What the addon draws

Rows 1 to 66 stand. Two rows are new:

| # | Row | Source |
|---|---|---|
| 67 | The chat summary with its Group line off | `core/WhatGroup.lua`, `NOTIFY_ROWS` |
| 68 | A test-mode verb refused by the `perf` hold | `settings/Slash.lua`, `isPerfHeld` |

An activity the client has no data for is not a new state on screen: it draws `Instance: Unknown` and no teleport, as
the `sparse` sample does. No event-driven feature is new.

## 1.2 Inventory (groups A to H)

As `docs/test-sim/2026-12-30/01_INVENTORY.md` lists it, with its three fixes in place:

- **A. Test mode.** One handler and four literal, session-only samples: default, `sparse`, `long` and `raid`.
- **B, C.** No unlock preview, no simulator.
- **D. One-shot previews.** `/wg test notify [sparse|long|raid]`, the *Test notification* button, the skin picker.
- **E. Sample people.** The leader only, from the library.
- **F. Suites.** `test_testmode`, `test_real_name`, `test_frame`, `test_notify` and `test_skin_picker`, plus
  `test_disabled` (row 68) and `test_debug_coverage` (the one `popup shown` line a preview writes).
- **G. Smoke rows.** TEST-1 to TEST-20, POPUP-1 and PANEL-25. TEST-4, TEST-15, TEST-17, TEST-18, TEST-20 and PANEL-25
  have a blank Result.
- **H. Docs.** Current: `docs/frame.md`, `docs/slash-dispatch.md`, `docs/scope.md`, `docs/module-map.md`,
  `docs/testing.md`, `README.md`.

## 1.4 Game content

Unchanged. Map 2805 and spell 1254400 are in the teleport list, checked against build 12.1.7.71586 and still the newest
in today's seed step. Map 3004 is read in game by TEST-20. `## Interface: 120107` is the Live Retail number.

## 1.5 Secret values and combat

Unchanged on the display. The report's new role line is driven with secrets (`test_debug_coverage`).

## 1.7 The baseline

At `da646e4`: `lua tests/run.lua` 1252 passed, 0 failed, 1 skipped, at `--jobs 1` and `--jobs 4`; `luacheck .` 0
warnings / 0 errors; the seed tests pass. Green.
