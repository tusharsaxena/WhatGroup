# 03 - Evidence (2026-12-31)

Everything was run at `ae08d73`. The scope of each count is stated with it.

## A. Mechanical runs

| Command | Result |
|---|---|
| `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | 0 warnings / 0 errors in 86 files (its config excludes `libs/`, `tests/_kit/` and the frozen stores) |
| `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` | exit 0; 1251 passed, 0 failed, 1 skipped, 1252 total |
| `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` | OK |
| `lua tests/perf.lua`, bounded | exit 0; 15 checks, 0 over |
| `bash tests/_kit/run-automated-tests.sh --suite complexity --no-bundle`, bounded | pass; 0 warnings, 19755 NLOC, 2664 functions, highest CCN 15 |

**Drift** from the newest record, `docs/automated-tests/20261226-134214/` (19154 NLOC, 2595 functions, highest CCN 15): no function
crossed a threshold and no file entered the band. `tests/test_libka0s.lua` and `tests/test_panel.lua` left it.

**File sizes.** `git ls-files '*.lua' | grep -vE '^(libs/|tests/_kit/)' | xargs wc -l | sort -n`. Covers every tracked authored Lua
file, `tests/` included; leaves out the two vendored trees.
```
1413 modules/Frame.lua
1280 core/WhatGroup.lua
1169 tests/test_testmode.lua
 960 tests/test_debuglog.lua
```

**Line endings.** The playbook's `git ls-files -z` byte count over all 1175 tracked files, vendored included: 0. `.gitattributes:26` is
`* text=auto eol=crlf`, with `*.sh text eol=lf` and `*.py text eol=lf`.

## B. Vendored library and quirks block

- `CLAUDE.md:56` reads `Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.152.0 (MIT).` The README has no such line.
- `diff -r` of the tag's `LibKa0s/` (from `git archive`) against `libs/LibKa0s/`: no file differs. Files are missing only here: the pruned
  Forever files (`LibKa0s forever: no.`) and the undeclared icons.
- `diff -r` of the tag's `testkit/` against `tests/_kit/`: empty.
- `docs/midnight-quirks.md:5` is `<!-- BEGIN VENDORED: quirks catalog v2.154.0 (source: WowAddonStandards) -->`. Lines 6 to 329, with
  CR removed, diffed against the standard's `client-quirks.md`: empty.
- Re-vendor records: every tag the history vendored has one.

## C. The disabled state

Measured from the TOC's load list, `libs/` left out.

| Registered | Undone |
|---|---|
| `core/WhatGroup.lua:140` `EventRegistry:RegisterCallback("SetItemRef", ...)` | `:469` `EventRegistry:UnregisterCallback("SetItemRef", WhatGroup)` |
| `:420` `GROUP_ROSTER_UPDATE` | `:463` |
| `:421` `LFG_LIST_APPLICATION_STATUS_UPDATED` | `:464` |
| `:427` `PLAYER_REGEN_DISABLED` | `:465` |
| `:428` `PLAYER_REGEN_ENABLED` | `:466` |
| `:487` `PLAYER_REGEN_ENABLED` for an owed hide, in combat only | `:495`, the first line of its own handler |

- **Timers and frames.** `NS.StandDown` calls `WipeCapture` (`:474`), `FrameStandDown` (`:477`) and `HideSkinPicker` (`:480`, which cancels
  its login timer and the notice at `core/SkinSetup.lua:327` and `:329`).
- **Stand-up** (`:503`) registers again and reads the current settings, never a snapshot.
- **One latch.** `core/LifecycleSetup.lua:38` looks up `LibKa0s-Lifecycle-1.0`. There is no second teardown.
- **Hooks.** The only registrations that stay are `hooksecurefunc` bodies, and they return while stood down.

`tests/test_disabled.lua` against the ten steps of `slash-commands-§7`:

| Step | Test |
|---|---|
| 1 non-empty baseline | `:155` |
| 2 through the write seam | `:184` |
| 3 set empty, by count and name | `:171`, red under `:175` and `:177` |
| 4 no timer or `OnUpdate` | `:225`, `:251` |
| 5 frames hidden | `:287` |
| 6 events fired anyway, each reaching a handler | `:322`; `:356` `assertTrue(mock.__fireUnconditional(NS.addon, ev, ev) >= 1, ...)` |
| 7 the slash surface, by hold | `:375`, `:451`, `:481`, `:511` |
| 8 the launcher | `:547`, `:578`, `:627` |
| 9 re-enable from current state | `:655`, `:669` |
| 10 both orders of the two holds | `:692`, `:713` |

## D. LibKa0s wiring

`grep -nE 'LibStub\("LibKa0s' core/*.lua settings/*.lua modules/*.lua`. Each module's own setup file:
`core/CoreSetup.lua:50`, `SkinSetup.lua:80`, `MediaSetup.lua:50`, `EnvSetup.lua:41`, `DebugLogSetup.lua:20`, `LauncherSetup.lua:42`,
`LifecycleSetup.lua:38`, `Compat.lua:36`; `settings/SchemaSetup.lua:236`, `OptionsSetup.lua:17`, `Slash.lua:143`. Each lookup is silent
(`true`) and has a stub, held to the live surface by `tests/test_surface_parity.lua`.

No authored file has `EditBox`, `InputBoxTemplate`, `OnEditFocusLost` or `OnEnterPressed` in use, so there is no text box.

## E. WG-97

`docs/ARCHITECTURE.md:359`, the end of the paragraph:
```
... `docs/debug-coverage/` (...), `docs/pre-release-checklist/` (...), and `docs/settings-rework/` (...), as documentation-§3
names them (standard v2.129.0). The kit's prose gate skips the last three by name from kit revision 73.
```
`tests/_kit/prose_lists.lua:78` and `:88`:
```
-- `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/` joined at kit revision 73:
    "docs/seed-research/", "docs/test-sim/", "docs/settings-rework/",
```
`docs/debug-coverage/`, `docs/pre-release-checklist/` and `docs/settings/` are in no line of `SKIPPED_DIRS`.

`docs/ARCHITECTURE.md:439`: "the largest authored file is `modules/Frame.lua` at 1413 lines, then `core/WhatGroup.lua` at 1284".
`wc -l core/WhatGroup.lua`: 1280. The other figures in that paragraph match.

## F. WG-76

`wc -l docs/ARCHITECTURE.md`: 439.

## G. The issue store

`gh issue list --state all --limit 200 --json number,title,state,body,labels,url`: open #2 (`state:triaged`, medium). Closed
`state:will-not-do`: #5, #7, #9, #10, #11, #12, #13, #14, #18, #21, #24. Every issue carries a state label.

## Checks not run or not applicable

- **In-game checks** were not run. They are the owner's.
- **`forever-quirks`, ForeverDB and Forever seeds:** not applicable, Clients is `Retail`.
- **The save box check:** not applicable, there is no text box.
