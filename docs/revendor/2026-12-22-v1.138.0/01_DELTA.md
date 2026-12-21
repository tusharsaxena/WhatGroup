Delta: LibKa0s v1.137.0 -> v1.138.0

The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.138.0 LibKa0s testkit tools`, tag object `7faae3b1`, commit `7ad5fbc1`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.138.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-21-is-redesign-lk140` and is pushed only at that run's finalize. The run is item IR-RV-WhatGroup of Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/`, on WhatGroup's `feat/2026-12-21-is-redesign-lk140`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.31.2) non-interactively: no owner interview (the run's plan decides adoption; WhatGroup's row is "Re-vendor and icons only") and no GitHub writes. The installed skill predates v1.138.0's Forever opt-in (LibKa0s#153), so the `LibKa0s forever:` line was written by hand per the run's plan; the tag's own `tools/prune-icons.lua` already performs the Forever prune.

## Step 0 Pre-flight (this addon)
- Newest single-tag bundle: `2026-12-20-v1.137.0`, line 1 `Delta: LibKa0s v1.135.0 -> v1.137.0`. Its re-vendor commit `3b46ffe` names v1.137.0 and its parent names v1.135.0 (`git show 3b46ffe^:CLAUDE.md | grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9.]+'`). Result: ok, no base correction.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `56:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.137.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `3b46ffe`, whose CLAUDE.md names v1.137.0. The two agree.
- `diff -rq <v1.137.0 extract>/LibKa0s libs/LibKa0s` lists only `Only in <extract>/LibKa0s/media/...` lines (undeclared icons, the voice packs); `diff -rq <v1.137.0 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.137.0..v1.138.0` lists 22 commits. `git -C ../LibKa0s diff --stat v1.137.0 v1.138.0 -- LibKa0s testkit tools`: 46 files changed, 5156 insertions(+), 1296 deletions(-).

## 3b/3c Per-file minors
Command: 3c's loop over the tag's `LibKa0s/LibKa0s.xml` and `LibKa0s/LibKa0sForever.xml`. Rows that differ (an empty Old is a file new in this range):

| File | Old | New |
|---|---|---|
| `CoreIcon.lua` | | `ICON_MINOR = 1` |
| `TooltipBlock.lua` | 3 | 4 |
| `TooltipBlockRoles.lua` | | `ROLES_MINOR = 1` |
| `FeedModel.lua` | 8 | 9 |
| `FeedRow.lua` | 8 | 9 |
| `WaypointArrowProvider.lua` | | `PROVIDER_MINOR = 1` |
| `SkinPaintExtras.lua` | 19 | 20 |
| `SkinPaintTitle.lua` | | `TITLE_MINOR = 1` |
| `SkinPaintControls.lua` | 21 | 22 |
| `SkinEUI.lua` | 5 | 6 |
| `Widgets.lua` | 34 | 35 |
| `WidgetsReorder.lua` | 7 | 8 |
| `WidgetsAutocomplete.lua` | 8 | 9 |
| `WidgetsHeader.lua` | 7 | 8 |
| `WidgetsReorderPool.lua` | | `POOL_MINOR = 1` |
| `WidgetsVirtualBand.lua` | | `BAND_MINOR = 1` |
| `Export.lua` | 1 | 2 |
| `ExportWindow.lua` | 2 | 3 |
| `DebugLog.lua` | 26 | 27 |
| `DebugLogDiagnostics.lua` | 18 | 19 |
| `Options.lua` | 42 | 43 |
| `OptionsFlow.lua` | 4 | 5 |
| `OptionsIdSuggest.lua` | 2 | 3 |
| `OptionsIdList.lua` | 9 | 10 |
| `OptionsTabbed.lua` | 4 | 5 |
| `OptionsScroll.lua` | 14 | 15 |
| `OptionsNav.lua` | 7 | 8 |
| `OptionsIconChooser.lua` | 2 | 3 |
| `IconBrowserWindow.lua` | 3 | 4 |
| `ForeverDB.lua` (now in `LibKa0sForever.xml`) | 8 | 10 |
| `ForeverDBCreatures.lua` (Forever) | 2 | 3 |
| `ForeverDBLoad.lua` (Forever) | 1 | 2 |
| `Recipes.lua` (Forever) | 2 | 3 |
| `RecipesForever.lua` (Forever) | 1 | 2 |

No file removed from the payload. `LibKa0sForever.xml` is new, and `LibKa0s.xml` no longer lists the six Forever files (`ForeverDB.lua`, `ForeverDBCreatures.lua`, `ForeverDBLoad.lua`, `Recipes.lua`, `RecipesForever.lua`, `GatherNodes.lua`). 3b: the constants in `libs/LibKa0s/*.lua` agreed with the v1.137.0 claim. No cross-major skew.

## 3d Diffs
Before the copy: the files above differ, the six new files and `LibKa0sForever.xml` are `Only in <extract>`, plus the undeclared icons and voice packs. No `Only in libs/LibKa0s` line. Kit: `README.md`, `framework.lua`, `loader.lua`, `mock_paint.lua`, `test_diagnostics_contract.lua`, `vendor_sync.lua` differ. After the whole copy and before the prune, both content diffs (`diff -rq --strip-trailing-cr`) and both byte diffs were empty.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' core modules settings defaults locales`: Compat, Core, DebugLog, Env, Launcher, Lifecycle, Media, Options, Schema, Sim, Skin, Slash, Tooltip, Widgets. Unchanged. Moved majors this addon consumes: Core (CoreIcon), Skin, Widgets, DebugLog, Options. TooltipBlock, Export, Feed, IconBrowser, WaypointArrow, ForeverDB and Recipes are not looked up. No `__Attach*` site (`grep -rn '__Attach' core modules settings` is empty).

## 3f Kit revision
`Kit.VERSION` 78 -> 81. Both payloads move together; the pairing rule holds by construction.

## 3g Contract delta
Read for the consumed majors that moved, against the tag's `CHANGELOG.md` v1.138.0 *What a consumer owes* lines (lines 17, 24, 47, 54, 121 of the block).

**Blockers** (all fixed in the re-vendor commit, all mechanical; no decision needed):

1. **The explicit LibKa0s load list** (`tests/loader.lua`, held to `LibKa0s.xml` by the harness): the six Forever files leave it (this addon declares `forever: no`, so they are pruned), and six files join it in XML order: `CoreIcon.lua`, `TooltipBlockRoles.lua`, `WaypointArrowProvider.lua`, `SkinPaintTitle.lua`, `WidgetsReorderPool.lua`, `WidgetsVirtualBand.lua`. The run's first red was `loadfile(libs/LibKa0s/ForeverDB.lua) failed`.
2. **Degraded Options stub parity** (`tests/test_surface_parity.lua` "the Options helpers stub carries the whole live surface": "KeepProbe is missing"): OptionsTabbed 5 adds `O.KeepProbe(ctx, fn)` (CHANGELOG line 121: "a host stub of the instance answering `Kit.assertSurfaceParity` adds `KeepP...`"). Fix: an inert `H.KeepProbe` in `settings/OptionsSetup.lua`'s library-absent stub.
3. **The bounded header title** (SkinPaintTitle 1, SkinPaintExtras 20, LibKa0s#140): once the band has a width, S.Header lays a CENTER title with two anchors (LEFT and RIGHT on the band, symmetric insets) instead of one point. `tests/test_frame_skin.lua`'s `assertHeaderOnBand` pinned "one anchor on the title". Fix: the assertion accepts the one point (unlaid) or the two bounded anchors, each on the band, at y 0, symmetric for CENTER.
4. **The 0.08 icon crop** (CoreIcon 1, `ICON_CROP = 0.08`, owner's R10): `S.IconBorder` now zooms to 0.08..0.92. `tests/test_frame_skin.lua` pinned the teleport icon's `0.07 0.93 0.07 0.93`; re-pinned at `0.08 0.92 0.08 0.92` (CHANGELOG line 17: "re-pin a suite pinning ... a 0.07 crop").

**Known contract changes that do not bite here:**
- DebugLog 27 / DebugLogDiagnostics 19 stepped reports: opt-in (`stepReports`); WhatGroup does not opt in, and the diagnostics contract suite is green unchanged.
- Options 43 first-visit stepping: no WhatGroup suite reads every row of a first visit in the same call; green unchanged.
- No suite pins any of the moved minors, `KIT_VERSION` or Core's `MODULES`.

## 3h Unrecorded vendored tags
None: the listing's `grep -vxF -f recorded vendored` printed nothing.

## 3i Icon declaration, and the Forever line
- `LibKa0s icons:` (CLAUDE.md:57) kept unchanged: `git -C ../LibKa0s diff --stat v1.137.0 v1.138.0 -- LibKa0s/media` is empty, and no new library-drawn art reaches a surface this addon wires. Owner's in-client smoke stays the backstop: a pruned icon resolves to a path and draws blank, and hand lists have drifted before (`tests/test_mediasetup.lua:19` here).
- **New:** `LibKa0s forever: no.` written directly under the icons line (there is no sounds line), per the run's plan (`no` for every addon but TradeCraft and Item Search). WhatGroup reads neither `LibKa0s-ForeverDB-1.0` nor `LibKa0s-Recipes-1.0`. `WhatGroup.toc` lists only `libs\LibKa0s\LibKa0s.xml`, never `LibKa0sForever.xml` (`grep -n -i forever WhatGroup.toc` is empty).
- The tag's `tools/prune-icons.lua .` printed: `16 icon(s) declared; kept 18 file(s), removed 5824`; `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`; `forever no; kept 0 file(s), removed 7` (`LibKa0sForever.xml` and its six files).

## 3j Tests that assume the whole icon folder
`tests/test_mediasetup.lua` reads the catalog and the shipped folder against the declaration, unchanged; no blocker.
