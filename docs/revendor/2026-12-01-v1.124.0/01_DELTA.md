Delta: LibKa0s v1.113.0 -> v1.124.0

Recorded before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.124.0 LibKa0s testkit tools` (tag commit d77d4858). This run is Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, item RV124-WG. It covers Steps 0 to 4 only: copy, delta, blockers and bundle. Candidates and adoptions (Steps 5 to 7) belong to milestone M2, and the run decided them upfront.

## Step 0 pre-flight

The newest single-tag bundle is `2026-11-20-v1.108.0`, and its line 1 reads `Delta: LibKa0s v1.107.0 -> v1.108.0`. The provenance line before that re-vendor (`dc98caf^`, `git show dc98caf^:CLAUDE.md`) named v1.107.0, so the result is ok and no correction is owed.

## 3a Base

- `grep -n '[Bb]undles' CLAUDE.md` named v1.113.0 before the roll (CLAUDE.md:50).
- The last payload commit, `git log -1 --format=%h -- libs/LibKa0s tests/_kit`, is e344076 ("FB2-WG-02: Re-vendor the re-cut LibKa0s v1.113.0"), and its CLAUDE.md names v1.113.0. The two agree. The one CLAUDE.md commit since then, 4fbf4c8 (SF-GATE-01), left the line alone.
- Before the copy, the payload equalled the library at v1.113.0. `diff -rq --strip-trailing-cr` of `libs/LibKa0s` against a v1.113.0 extract printed only `Only in <extract>/LibKa0s/media/icons: ...` (undeclared icons) and `Only in <extract>/LibKa0s/media/sounds: callout` (no `LibKa0s sounds:` line, which means none). `diff -rq` of `tests/_kit` printed nothing. Result: payload-matches.
- `git -C ../LibKa0s log --oneline v1.113.0..v1.124.0` lists 93 commits. `git -C ../LibKa0s diff --stat v1.113.0 v1.124.0 -- LibKa0s testkit` reports 46 files changed, 13288 insertions and 242 deletions.

## 3b/3c Per-file minors that moved

Old is this addon before the copy; new is v1.124.0. The constants this addon carried matched v1.113.0's, so the line and the bytes agreed. Command: the 3c loop over `git -C ../LibKa0s show v1.124.0:LibKa0s/LibKa0s.xml`.

```
CorePixel.lua            PIXEL_MINOR 1 -> 2
Tooltip.lua              LibKa0s-Tooltip-1.0 1 -> 2
TooltipBlock.lua         (new) LibKa0s-TooltipBlock-1.0 1
ForeverDB.lua            (new) LibKa0s-ForeverDB-1.0 4
Verdict.lua              (new) LibKa0s-Verdict-1.0 3
VerdictConstants.lua     (new) CONSTANTS_MINOR 1
VerdictClassData.lua     (new) CLASSDATA_MINOR 1
VerdictTierTokens.lua    (new) TIERTOKENS_MINOR 1
VerdictEvaluate.lua      (new) EVALUATE_MINOR 1
VerdictReads.lua         (new) READS_MINOR 1
VerdictCollect.lua       (new) COLLECT_MINOR 1
VerdictFacts.lua         (new) FACTS_MINOR 1
VerdictScore.lua         (new) SCORE_MINOR 1
VerdictGear.lua          (new) GEAR_MINOR 2
VerdictSettings.lua      (new) SETTINGS_MINOR 2
Feed.lua                 (new) LibKa0s-Feed-1.0 3
FeedModel.lua            (new) MODEL_MINOR 5
FeedRow.lua              (new) ROW_MINOR 4
FeedRowFit.lua           (new) FIT_MINOR 1
FeedInput.lua            (new) INPUT_MINOR 2
FeedPreview.lua          (new) PREVIEW_MINOR 1
Media.lua                LibKa0s-Media-1.0 13 -> 14
Widgets.lua              LibKa0s-Widgets-1.0 30 -> 31
WidgetsDragHandle.lua    DRAG_MINOR 17 -> 18
WidgetsHeader.lua        HEADER_MINOR 2 -> 3
WidgetsDragPlace.lua     (new) PLACE_MINOR 1
DebugLogDiagnostics.lua  DIAG_MINOR 11 -> 15
Options.lua              LibKa0s-Options-1.0 38 -> 39
OptionsTabs.lua          TABS_MINOR 17 -> 18
OptionsSwitch.lua        SWITCH_MINOR 1 -> 2
OptionsIconChooser.lua   (new) CHOOSER_MINOR 1
IconBrowser.lua          BROWSER_MINOR 2 -> 3
Sim.lua                  LibKa0s-Sim-1.0 5 -> 6
```

Every other file in the tag's `LibKa0s.xml` kept its minor. There are 23 new files and no cross-major skew, and no `NEEDS_*` floor rises.

## 3d Diffs

Both payloads are copied whole, and the diffs are re-run after the copy and before the prune (see 05_SUMMARY.md for the result).

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'` finds these lookups:

- Compat at core/Compat.lua
- Core at core/CoreSetup.lua
- DebugLog at core/DebugLogSetup.lua
- Env at core/EnvSetup.lua
- Launcher at core/LauncherSetup.lua
- Lifecycle at core/LifecycleSetup.lua
- Media at core/MediaSetup.lua
- Skin at core/SkinSetup.lua
- Sim at core/TestPreview.lua
- Tooltip at modules/Frame.lua
- Widgets at modules/FrameLayout.lua
- Options at settings/OptionsSetup.lua
- Schema at settings/SchemaSetup.lua
- Slash at settings/Slash.lua

No site is new or unrecorded. The new majors (TooltipBlock, ForeverDB, Verdict, Feed) have no lookup site.

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua` reports revision 60 -> 68. Both payloads move together in one commit, so the pairing rule (v1.9.0+ takes kit 11+) holds by construction.

## 3g Contract delta

These consumed majors moved: Tooltip (1 -> 2), Widgets (30 -> 31, WidgetsHeader 3, WidgetsDragHandle 18), Media (14), Options (39), Sim (6) and Core's CorePixel (2). The library's re-vendor notes (CHANGELOG v1.123.0, *Re-vendor notes (REL-01)*) state that "every change is additive" and that no floor rises. The one behavior change they name is the FeedModel nudge, and this addon has no Feed host. `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit` finds no site, so no host-supplied member's call site can have moved.

### Blockers (fixed in the re-vendor commit)

1. **Kit 68 suite inventory.** The new kit suite `test_toc_paths` must be declared in `tests/run.lua`'s suites (`{ name = "test_toc_paths", dir = "tests/_kit/" }`), or `Kit.assertSuiteInventory` fails. `toc_paths.lua` and `mock_foreverdb.lua` are helpers and need no entry. Every path a `WhatGroup.toc` comment names resolves, so the new gate passes.
2. **The explicit LibKa0s file list.** `tests/loader.lua` lists every `LibKa0s.xml` file in XML order, and `tests/test_harness.lua` checks that order. It gains the 23 new files in XML order: `TooltipBlock.lua` after `Tooltip.lua`; `ForeverDB.lua` and the eleven Verdict files after `Item.lua`; the six Feed files after `Toast.lua`; `WidgetsDragPlace.lua` after `WidgetsBar.lua`; and `OptionsIconChooser.lua` after `OptionsMedia.lua`. Evidence: `diff` of the vendored and v1.124.0 `LibKa0s.xml` file lists. The stale "nothing here adopts it" comment on `Tooltip.lua` is corrected, because modules/Frame.lua uses `PlaceBeside`.
3. **Options 39 instance members.** `OptionsIconChooser.lua` attaches `O.IconChooser`, `O.IconChooserLease`, `O.IconChooserStandDown`, `O.IconChooserStandUp` and `O.IconChooserIsStoodDown` to every instance. `tests/test_surface_parity.lua`'s Options parity must ignore the five, because the degraded Helpers stub in `settings/OptionsSetup.lua` carries no icon-chooser row.

No exact-minor pin on a moved file was found in `tests/`.

## 3h Span

`v1.109.0`, `v1.112.0` and `v1.113.0` were vendored (74e6b5e/5414c6a, 548a0f5, 33ebd4b/e344076) and never got a bundle. The span bundle is `docs/revendor/2026-12-01-v1.109.0-v1.113.0/`.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` finds CLAUDE.md:51, directly under the provenance line: `chevron-down, chevron-up, clear, close, confirm, copy, eye, info, lock, move, reset, settings, unlock, volume-high.` The line is kept unchanged, because this run adopts nothing that draws a new icon. Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`), so the owner's in-client smoke is the backstop. There is no `LibKa0s sounds:` line, which means none.

## 3j Whole-folder icon tests

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'` finds tests/test_mediasetup.lua:132, 145, 171-180, 193 and 265. Earlier re-vendors already narrowed these to declared names and the catalog, and they passed on v1.113.0's pruned folder. This is not a blocker.
