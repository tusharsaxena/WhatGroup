# Test and sim mode re-look, 2026-12-26: inventory

Run by `/dev-copilot:wow-test-sim-mode-data` (dev-copilot 2.37.0, Phase 1), read-only on addon code, ahead of a
release of every roster addon. The owner's request (2026-12-26): "regenerate test/sim mode data for all addons in the
roster". Branch `feat/2026-12-26-release`.

**Focus.** The last deep re-look is `docs/test-sim/2026-12-16/` (frozen; TS2-1 to TS2-3 landed, TS2-4 to TS2-6
deferred), and the last release answer is `docs/automated-tests/20261217-224016/ANALYSIS.md` (*Refreshed*, citing it).
This file cites that bundle for everything it covered and records what moved since the tag `2.1.0-release` (`3be4fd4`,
2026-12-17).

`git diff --stat 2.1.0-release HEAD -- core/TestPreview.lua core/SkinSetup.lua defaults WhatGroup.toc` is **empty**:
the sample data, the skin picker's preview table, the teleport seed and `## Interface: 120107` are unchanged. The code
that moved, all of it outside the data:

| Commit | Change | Surface |
|---|---|---|
| `cf72e9f` WT-WG | The debug console's title reads "WhatGroup" (`NS.BRAND_SHORT`) | the library's debug console |
| `8a0c551` PL-R | The popup's opens print `[TIMING]` lines through the console's open timer; the `timing` diagnostics section; the no-library stub | none drawn (debug only) |
| `3882216`, `7d6dd5d`, `d7ead09` | Long-frame watch not armed; frame-budget perf scenarios; `Large data: none` | none drawn |
| `58cd0c8` | The teleport button's art cropped 0.08 a side by the library (`ICON_CROP`) | the popup's teleport button (sample and live) |
| `a52bb43` … `d5a7560` | Re-vendors to LibKa0s v1.137.0 … v1.142.0; `settings/Panel.lua` General tabs `keep = true` (kept tabs, OptionsTabbed minors 4 to 6) and the Options stub's kept-tab members | the settings panel |

The standards check and the inventory still cover the whole addon.

- **Standard:** v2.142.0 (2026-12-26), read from the sibling `WowAddonStandards` checkout, clean and at
  `git ls-remote origin master` (`10ff37b`), every section the command lists by the index's Sections list.
  `standards/preview-mode.md` last changed in `b72fee3` (a rename mention): no preview-mode rule moved since the
  2026-12-16 bundle's v2.134.0.
- **Sim major:** the addon ships no simulator (2026-12-16 group C: H1 to H10 do not bind; preview-mode *The in-game
  simulator* is a MAY). It reads only the shared sample from `LibKa0s-Sim-1.0` (`Sim.Sample("retail")`,
  `core/TestPreview.lua:29`); the Sim document at the vendored tag (`git -C ../LibKa0s show
  v1.142.0:docs/api/Sim/version-9.3.13.8-docs.md`, *Sample characters*) is unchanged from v1.135.0's for that read.
- **Provenance:** `CLAUDE.md:56` names LibKa0s v1.142.0; every binding tag preview-mode names is at or below it.
- **Clients:** `retail` (`roster_clients.py WhatGroup`). One client column.
- **Deviations read:** `docs/ARCHITECTURE.md` → `## Documented deviations`; none bears on the preview surfaces.

## 1.1 What the addon draws (the focus rows)

The full row list is the 2026-12-16 bundle's 65 rows (`docs/test-sim/2026-12-16/02_COVERAGE.md`), re-read against
today's code and unchanged in meaning. The rows below are what moved since `2.1.0-release`.

| Row | Feature or state | Source |
|---|---|---|
| W1 | The teleport button's art cropped 0.08 (sample and live) | `modules/FrameSkin.lua` (library `ICON_CROP`) |
| W2 | The popup's open timer and `[TIMING]` lines | `modules/Frame.lua` (`openTimer`), `core/DebugLogSetup.lua` |
| W3 | The debug console's title | `core/DebugLogSetup.lua` |
| W4 | The General page's tabs kept: the Master-controls *Test mode* row and the *Test notification* button on a tab body that is re-shown rather than rebuilt | `settings/Panel.lua` (`GENERAL_OPTS.keep`) |

**Event-driven features new since `2.1.0-release`:** none.

## 1.2 Inventory of test and sim data (groups A to H)

Unchanged in content since `docs/test-sim/2026-12-16/01_INVENTORY.md`:

- **A. Test mode.** `/wg test` with the held words `sparse` and `long`, the Master-controls row, the launcher entry, the
  skin picker's eye; data in `core/TestPreview.lua` (deterministic, session-only; the leader from `Sim.Sample("retail")`).
  `modules/Frame.lua`'s test-mode show now brackets its build in the open timer (`t:Done("test mode")`); what it draws
  is unchanged.
- **B. Unlock preview.** None.
- **C. Simulator.** None.
- **D. One-shot previews.** `/wg test notify [sparse|long]` and the panel's *Test notification* button, with their
  amber PREVIEW strip (2026-12-16 TS2-1); the skin picker's `PREVIEW` table (`core/SkinSetup.lua`).
- **E. Sample people.** The leader from `Sim.Sample("retail")`; no addon-owned person literal outside `tests/`
  (`tests/test_real_name.lua`).
- **F. Suites.** `tests/test_testmode.lua` (state words, the preview strip, no synthetic activityID reaching the client);
  new since 2.1.0 and touching a preview path: `tests/test_frame_timing.lua` (one `[TIMING]` line per open, the
  test-mode and preview opens included); `tests/test_panel.lua` (the kept General tabs).
- **G. Smoke rows.** TEST-1 to TEST-19 and POPUP-1, signed off through the 2026-12-25 owner pass (`83cdafa`); the
  2026-12-16 side finding SF2-1 (TEST-13's Result) is left to the owner as recorded there.
- **H. Docs.** `docs/frame.md` (`## Test mode`, `## One-shot preview`), `docs/slash-dispatch.md`, the README's usage.

## 1.4 The client split

Retail only. The sample's game content (the teleport spell 1254400, the synthetic activityID 990001 that never reaches
the client) is unchanged and `## Interface: 120107` is unchanged since TEST-16 read it in game, so currency stands for
the 12.1.7 season.

## 1.5 Secret values and combat

Unchanged since the 2026-12-16 bundle: test mode ends on combat start and refuses in it; the popup's live data is
captured out of combat. No new render path receives a secret value.

## 1.7 The baseline

At `HEAD` (`3b11f9c`), through `~/.claude/dev-copilot/bin/ka0s-bounded`, output in the session scratchpad:

- `lua tests/run.lua`: **1221 passed, 0 failed, 1 skipped** (1222).
- `luacheck .`: **0 warnings / 0 errors** in 82 files.

Green.
