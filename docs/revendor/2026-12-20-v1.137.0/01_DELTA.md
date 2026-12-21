Delta: LibKa0s v1.135.0 -> v1.137.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.137.0 LibKa0s testkit tools`, tag object `19be9735`, commit `3a37d229`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.137.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-19-perf-loads-windows` and is pushed only at that run's finalize. The run is item PL-RV-WhatGroup of Ka0sAddonsCommonTasks `docs/2026-12-19-PERF_LOADS_WINDOWS/` (`M4_REVENDOR_STEP.md`), on WhatGroup's `feat/2026-12-19-perf-loads-windows`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) non-interactively: no owner interview (the run's plan decides adoption, in PL-R-WhatGroup) and no GitHub writes. v1.136.0 was never vendored here, so the range spans two library tags.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-16-v1.135.0`, line 1 `Delta: LibKa0s v1.134.0 -> v1.135.0`; its re-vendor commit `e53b673` names v1.135.0 and its parent names v1.134.0 (`git show e53b673^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]...'`). Result: ok, no base correction.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `56:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.135.0 (MIT).`
- `git log -1 --format='%h %s' -- libs/LibKa0s tests/_kit` -> `e53b673 R8B-RV1: re-vendor LibKa0s v1.135.0, standard v2.134.0`. The two agree.
- `diff -rq --strip-trailing-cr <v1.135.0 extract>/LibKa0s libs/LibKa0s` lists only `Only in <extract>/LibKa0s/media/...` lines (undeclared icons and the voice packs); `diff -rq <v1.135.0 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.135.0..v1.137.0` lists 41 commits. `git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 -- LibKa0s testkit tools`: 33 files changed, 5520 insertions(+), 417 deletions(-).

## 3b/3c Per-file minors
Command: 3c's loop over the tag's `LibKa0s/LibKa0s.xml`. Rows that differ (an empty Old is a file new in this range):

| File | Old | New |
|---|---|---|
| `Stepper.lua` (new major) | | `MINOR = 1` |
| `ForeverDB.lua` | 6 | 8 |
| `ForeverDBCreatures.lua` | | `CREATURES_MINOR = 2` (new in v1.136.0) |
| `ForeverDBLoad.lua` | | `LOAD_MINOR = 1` |
| `VerdictScore.lua` | 1 | 3 |
| `VerdictGear.lua` | 2 | 4 |
| `FeedPreview.lua` | 3 | 4 |
| `Skin.lua` | 19 | 20 |
| `Widgets.lua` | 33 | 34 |
| `WidgetsSearchBox.lua` | | `SEARCH_MINOR = 1` |
| `WidgetsLoading.lua` | | `LOADING_MINOR = 1` |
| `WidgetsVirtualList.lua` | | `VLIST_MINOR = 1` |
| `DebugLog.lua` | 25 | 26 |
| `DebugLogDiagnostics.lua` | 17 | 18 |
| `DebugLogTiming.lua` | | `TIMING_MINOR = 1` |
| `Options.lua` | 41 | 42 |
| `OptionsTabbed.lua` | 3 | 4 |
| `OptionsScroll.lua` | 13 | 14 |
| `OptionsSkinPicker.lua` | 14 | 15 |
| `OptionsSkinPickerQueue.lua` | 3 | 4 |
| `OptionsMedia.lua` | 5 | 6 |
| `IconBrowserSources.lua` | 1 | 2 |
| `IconBrowser.lua` | 5 | 6 |

No file removed, no `NEEDS_*` floor raised. 3b: the constants in `libs/LibKa0s/*.lua` agreed with the v1.135.0 claim. No cross-major skew.

## 3d Diffs
Before the copy: the files above differ, plus the undeclared icons and voice packs. No `Only in libs/LibKa0s` line. Kit: `framework.lua`, `inventory.lua`, `mock_foreverdb.lua`, `README.md`, `run-automated-tests.sh`, `skin_switch.lua` differ; `foreverdb_loads.lua`, `perf_budget.lua`, `test_foreverdb_loads.lua` are new.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/\|/tests/'`: Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Skin, Sim, Widgets, Tooltip, Options, Schema, Slash. Unchanged from the v1.135.0 bundle. Moved majors this addon consumes: Skin, Widgets, DebugLog, Options. Stepper, ForeverDB, Verdict, Feed and IconBrowser are not looked up.

## 3f Kit revision
`Kit.VERSION` 76 -> 78. Both payloads move together; the pairing rule holds by construction.

## 3g Contract delta
Read for the four consumed majors that moved, against the tag's `CHANGELOG.md` *What a consumer owes* lines and `docs/api/DebugLog/version-26.18.2.6.1-docs.md` (lines 53, 74).

**Blockers** (all fixed in the re-vendor commit, all mechanical; no decision needed):

1. **Degraded DebugLog stub parity** (`tests/test_surface_parity.lua` "the DebugLog stub carries the whole live surface"): the live console gains `CancelReport` (DebugLogDiagnostics 18; doc line 74: "a degradation stub for the console gains `CancelReport` (a no-op answering 0 ...)", naming WhatGroup's case) and `OpenTimer`, `TimingNote`, `Timings`, `TimingSection`, `WatchLongFrames` (DebugLogTiming 1; doc lines 25-47). Fix: inert members in `core/DebugLogSetup.lua`'s library-absent stub.
2. **Degraded Options stub parity** ("the Options helpers stub carries the whole live surface"): `ViewSwitch` and `ForgetTabs` (OptionsTabbed 4; CHANGELOG *Kept tabs*: "a degraded Options stub checked with `Kit.assertSurfaceParity` adds `ViewSwitch` and `ForgetTabs`"). Fix: `settings/OptionsSetup.lua`'s stub (`ViewSwitch` runs the switch it is handed; `ForgetTabs` forgets nothing).
3. **The explicit LibKa0s load list** (`tests/loader.lua`, held to the XML by the harness's "explicit LibKa0s list matches LibKa0s.xml" case): seven files added in XML order, `Stepper.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `WidgetsSearchBox.lua`, `WidgetsLoading.lua`, `WidgetsVirtualList.lua`, `DebugLogTiming.lua`.
4. **The stand-down registration survey** (`tests/test_disabled.lua`, seven cases): `ForeverDBLoad.lua` makes one shared frame at file load (`lib.__loadFrame`) that hears `PLAYER_ENTERING_WORLD` until it fires (its header, lines 43-45), on every client, and `rawRegs` read it as this addon's raw registration. Fix: the survey skips the library's shared frames by reference (`ForeverDB.__loadFrame`, `Stepper.__idleFrame`); the addon's own frames are still surveyed and none registers raw.
5. **The kit's new suite** `test_foreverdb_loads` declared in `tests/run.lua` (CHANGELOG: "the suite inventory goes red without it"). WhatGroup reads no ForeverDB data; no allowlist file is needed.

**Known contract changes that do not bite here:**
- `lib.SearchBox` debounces `onChange` by default: WhatGroup builds no search box (`grep -rn SearchBox core modules settings` is empty). No test types into one.
- `Skin:Repaint` paints only shown frames: no WhatGroup suite reads a hidden frame's paint after a skin change (the gate stays green with no edit); the popup is painted on show.
- Font preload at idle (`OptionsScroll` 14): opt-in; with no `fontPreload = "idle"` a panel show starts the stepped preload, and no suite counts the faces loaded in a show's frame.
- Re-pins: no suite pins Skin 19, Widgets 33, DebugLog 25, DebugLogDiagnostics 17, Options 41 or OptionsTabbed 3.

## 3h Unrecorded vendored tags
None: the listing's `grep -vxF -f recorded vendored` printed nothing.

## 3i Icon declaration
`LibKa0s icons:` (CLAUDE.md:57) kept unchanged: `git -C ../LibKa0s diff --stat v1.135.0 v1.137.0 -- LibKa0s/media` is empty, and the one new library-drawn art (the search box's clear mark) draws `close`, already declared, on a widget this addon does not build. Owner's in-client smoke stays the backstop: a pruned icon resolves to a path and draws blank, and hand lists have drifted before (`tests/test_mediasetup.lua:19` here). The prune ran from the tag's `tools/prune-icons.lua` after the copy.

## 3j Tests that assume the whole icon folder
`tests/test_mediasetup.lua` reads the catalog and the shipped folder against the declaration, unchanged; no blocker.
