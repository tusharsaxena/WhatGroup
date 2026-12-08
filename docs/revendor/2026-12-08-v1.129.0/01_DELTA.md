Delta: LibKa0s v1.124.1 -> v1.129.0

Recorded for the re-vendor commit, before the copy. Payload taken from the tag, never the sibling tree: `git -C ../LibKa0s archive v1.129.0 LibKa0s testkit tools` (tag object `a47890cf`, commit `1e8cca11`, pushed). Run under Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (milestone M6), item RV-WhatGroup: Steps 0 to 8 of `/dev-copilot:wow-revendor-libka0s`, non-interactive. The run's spec pre-decides the mandated adoptions (for this addon: `O.SkinNoticeArm`, LIB-PCS-25; no `LIB-*` finding and no #127 site name WhatGroup) and the lead's standing rules decide the rest. Declines go to the run's `DECLINES.md` register and to this addon's `docs/adoption-declines.md`, never to a GitHub issue (owner ruling, 2026-12-08).

## Step 0 pre-flight

Run for this addon: newest single-tag bundle `docs/revendor/2026-12-02-v1.124.1`, line 1 `Delta: LibKa0s v1.124.0 -> v1.124.1`; the provenance line before its re-vendor commit `c52687c` named v1.124.0: `ok`. No base correction is owed.

## 3a Base

- `grep -n 'Bundles' CLAUDE.md` -> `52:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.124.1 (MIT).` before the roll.
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` = `c52687c` (RV1241-WG), whose CLAUDE.md names v1.124.1. They agree.
- Payload check: `git -C ../LibKa0s archive v1.124.1 LibKa0s testkit` against `libs/LibKa0s` and `tests/_kit` with `diff -rq --strip-trailing-cr` differs only by `Only in <extract>` lines under `media/icons` and `media/sounds` (the last prune): the payload is v1.124.1.
- Range: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` is 69 commits, spanning v1.125.0 to v1.129.0, none of which this addon vendored. `git -C ../LibKa0s diff --stat v1.124.1 v1.129.0 -- LibKa0s testkit`: 56 files changed, 3727 insertions, 610 deletions.

## 3b/3c Per-file minors (old = this addon, new = v1.129.0)

Claimed (v1.124.1) and actual minors agree. The 3c loop over the tag's `LibKa0s.xml` prints these moves (`new` = a file new in this range):

```
Core.lua 20 -> 21                CorePixel.lua 2 -> 3
TooltipBlock.lua 1 -> 2          Lifecycle.lua 3 -> 4
Bus.lua 2 -> 3                   Schema.lua 3 -> 4
ForeverDB.lua 4 -> 6             Recipes.lua new -> 2
RecipesForever.lua new -> 1      GatherNodes.lua new -> 1
Verdict.lua 3 -> 4               VerdictSettings.lua 2 -> 3
Toast.lua 4 -> 5                 Feed.lua 4 -> 5
FeedModel.lua 6 -> 8             FeedRow.lua 5 -> 8
FeedRowFit.lua 2 -> 3            FeedPreview.lua 2 -> 3
CalloutSettings.lua 6 -> 7       Charts.lua 3 -> 4
Skin.lua 18 -> 19                SkinAce.lua 9 -> 10
Widgets.lua 31 -> 32             WidgetsDragHandle.lua 18 -> 19
WidgetsCopyWindow.lua 7 -> 8     WidgetsHeader.lua 3 -> 4
WidgetsDragPlace.lua 2 -> 3      Export.lua new -> 1
ExportWindow.lua new -> 1        DebugLog.lua 23 -> 24
DebugLogDiagnostics.lua 15 -> 17 DebugLogGates.lua 1 -> 2
Slash.lua 23 -> 24               Launcher.lua 11 -> 12
Options.lua 39 -> 40             OptionsWidgets.lua 46 -> 47
OptionsAppearance.lua 7 -> 8     OptionsSkinPickerQueue.lua 1 -> 2
OptionsMedia.lua 4 -> 5          OptionsIconChooser.lua 1 -> 2
IconBrowser.lua 3 -> 4           IconBrowserLease.lua new -> 1
Perf.lua 16 -> 17                Sim.lua 6 -> 7
SimPanel.lua 11 -> 12            SimPanelRender.lua 4 -> 5
```

Version keys per the tag's CHANGELOG v1.129.0 *Versions in this block* line. No file is behind; no cross-major skew. No `NEEDS_*` floor rises.

## 3d Diffs

Before the copy, `diff -rq --strip-trailing-cr <extract>/LibKa0s libs/LibKa0s` lists the moved files above, `LibKa0s.xml`, the six new files (`Export.lua`, `ExportWindow.lua`, `GatherNodes.lua`, `IconBrowserLease.lua`, `Recipes.lua`, `RecipesForever.lua`) and the undeclared icons and callout sounds the last prune removed. `<extract>/testkit` against `tests/_kit`: changed kit files plus the new `flush_notes.lua` and `mock_recipes.lua`. No `Only in libs/LibKa0s` or `Only in tests/_kit` line, so nothing is deleted.

## 3e Consumption map

`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/' | grep -v '/tests/'`: DebugLog (`core/DebugLogSetup.lua:20`), Media (`core/MediaSetup.lua:50`), Skin (`core/SkinSetup.lua:82`), Sim (`core/TestPreview.lua:26`), Lifecycle (`core/LifecycleSetup.lua:38`), Launcher (`core/LauncherSetup.lua:42`), Compat (`core/Compat.lua:36`), Env (`core/EnvSetup.lua:41`), Core (`core/CoreSetup.lua:46`), Widgets (`modules/FrameLayout.lua:61`), Tooltip (`modules/Frame.lua:566`), Options (`settings/OptionsSetup.lua:17`), Slash (`settings/Slash.lua:143`), Schema (`settings/SchemaSetup.lua:236`). Moved and consumed: Core, DebugLog, Skin, Sim, Lifecycle, Launcher, Widgets, Options, Slash, Schema. Unadopted majors in the payload (class C, Step 5): the rest, including the new Export, Recipes and GatherNodes.

## 3f Kit revision

`grep -n 'Kit.VERSION' <extract>/testkit/framework.lua tests/_kit/framework.lua`: 68 -> 72. Both payloads are copied whole in one commit, so the pairing rule is satisfied by construction. No suite pins the kit revision (`tests/test_harness.lua:24` asserts only a positive integer).

## 3g Contract delta

Read for the consumed moved majors in the CHANGELOG blocks v1.125.0 to v1.129.0 and their API docs (`docs/api/Options/version-40.5.47.3.7.2.9.18.3.1.4.21.1.13.7.5.8.8.12.2.1.2.5.2-docs.md`, `docs/api/Slash/version-24.2-docs.md`, `docs/api/Core/version-21.3-docs.md`, `docs/api/Widgets/version-32.4.7.19.3.8.8.8.4.2.3-docs.md`, `docs/api/Sim/version-7.3.12.5-docs.md`, `docs/api/DebugLog/version-24.17.2.5-docs.md`, `docs/api/Skin/version-19.1.28.11.20.19.2.1.21.1.4.10-docs.md`):

- Options: `O.TextRow{gapBelow}`, `O.Section{gapAbove}`, function tooltips, `lib.CreateMediaPicker` and `O.SkinNoticeArm` are additive and opt-in. The one tightened sentence is for a host test hard-coding `type(row.tooltip) == "string"` on a library row: the three such asserts here (`tests/test_keybinds.lua:126`, `tests/test_libka0s.lua:243`, `tests/test_settings.lua:174`) read this addon's own string tooltips, which do not change.
- Slash 24: `isPerfHeld` is an optional descriptor field; a new instance member `Sl:PerfHeldLine()` arrives, which the library-absent stub's parity case sees (below).
- Widgets 32 / WidgetsHeader 4: `Footer{pixelStopAt}` and `btn:SetTint` are opt-in; `W.HeaderButtons` keeps its arguments and its rest look when no tint is set (class A for the popup's marks).
- Core 21 / CorePixel 3, Sim 7 / SimPanel 12 / SimPanelRender 5, DebugLog 24, Lifecycle 4, Schema 4, Launcher 12, Skin 19: hygiene, secret-safe readers and additive members or descriptor fields only (`Skin.Escape` on every facade). Sim 7 accepts two more `d.panel` keys; this addon passes neither.
- `grep -rn '__Attach[A-Za-z]*' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: no host-supplied member.
- Suites pinning an exact minor or key of a moved major: none. The harness hand-types the library's file list (`tests/loader.lua`, `LIBKA0S`), so the six new files join it in XML order in this commit (the M3 hand-off names this file).

No blocker found before the copy.

## 3h Span

The Step 3h listing (horizon 2026-08-25) prints nothing: every tag this addon vendored has a bundle. No span bundle is owed.

## 3i Icon declaration

`grep -n 'LibKa0s icons:' CLAUDE.md` -> line 53, directly under the provenance line, kept as written (14 names: chevron-down, chevron-up, clear, close, confirm, copy, eye, info, lock, move, reset, settings, unlock, volume-high). No `LibKa0s sounds:` line, which reads as none. The tag's `docs/releasing.md` table *Library-drawn icons are the host's to declare* is unchanged from v1.124.1 (the section's `diff` is empty). Hand lists have drifted before (KickCD `tests/test_mediasetup.lua:28`, WhatGroup `tests/test_mediasetup.lua:19`); the owner's in-client smoke is the backstop.

## 3j Tests that assume the whole icon folder

`grep -rn "media/icons\|lib.ICONS\|\.ICONS)" tests --include='*.lua' | grep -v '/_kit/'`: `tests/test_mediasetup.lua:132` and `:265` read the `Media.ICONS` name list (no file open); `:145`, `:171` and `:193` open or list only the shipped, declared folder. No change owed.

## Dead stub mirrors

`grep -rn '__releaseChrome' . --include='*.lua' --exclude-dir=libs --exclude-dir=_kit`: none.

## After the copy

- `cp -r <extract>/LibKa0s/. libs/LibKa0s/` and `cp -r <extract>/testkit/. tests/_kit/`; then `diff -r --strip-trailing-cr` and `diff -rq` of both payloads against the extract were empty, before the prune. Nothing was deleted inside `libs/` or `tests/_kit/` by hand.
- Provenance line rolled to v1.129.0 at `CLAUDE.md:52`; the icons line under it (`:53`) is unchanged.
- `lua <extract>/tools/prune-icons.lua .` removed the 5828 undeclared icon files and the 362 callout sound files the copy restored; a second run printed `14 icon(s) declared; kept 16 file(s), removed 0` and `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 0`. All 14 declared names are Open Iconic. README credits unchanged.
- `tests/loader.lua`'s `LIBKA0S` list gains `Recipes.lua`, `RecipesForever.lua` and `GatherNodes.lua` after `ForeverDB.lua`, `Export.lua` and `ExportWindow.lua` after `WidgetsDragPlace.lua`, and `IconBrowserLease.lua` after `IconBrowser.lua`; the list now equals the tag's XML order (`diff` against the XML's file list is empty).

### Blockers the gate found (fixed in the re-vendor commit)

The first gate after the copy was 1154 passed, 4 failed. One was the loader's line endings (a rewrite left it LF where `.gitattributes` declares CRLF; renormalized). The other three: library-absent stubs checked by `Kit.assertSurfaceParity` lacked a public member this release added, the 3g class, fixed beside the payload:

- `tests/test_surface_parity.lua`, *the Slash stub carries the whole live surface*: `PerfHeldLine is missing`. Listed in the case's ignore with its reason: the stub may carry exactly one library string, `DISABLED_LINE_FORMAT` (slash-commands-§1), and this addon declines Perf, so no perf hold is taken and no caller asks for the line. The case's comment no longer says nothing is ignored.
- Same file, *the Options helpers stub carries the whole live surface*: `SkinNoticeArm is missing`. Listed in the ignore: the skin notice runs only through the library, so no degraded caller reaches it.
- Same file, *the degraded skin facade carries the whole live facade*: `Escape is missing`. Skin minor 19 put `S.Escape(token, text)` on every owner facade (LIB-TC-35). That case ignores nothing by design, so `core/SkinSetup.lua`'s degraded facade gains `S.Escape`, the library's `|cffRRGGBB<text>|r` from the Ka0s Default copy and `tostring(text)` for a token with no copy. A new case in `tests/test_skinsetup.lua`, *the degraded Escape wraps text as the live facade does*, pins its bytes against the live facade.

### Docs naming the bundled version as current

None outside the provenance line: `grep -rn 'v1\.124\.1' --include='*.md' .`, frozen bundles excluded, finds nothing; the docs cite kit revisions only as the revision a feature arrived in.

### Gate

`ka0s-bounded luacheck .` 0 warnings / 0 errors in 79 files; `ka0s-bounded lua tests/run.lua` 1159 passed, 0 failed, 1 skipped (1160); Retail-only, so no Forever run; `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` 26 tests OK. `docs/test-cases.md` regenerated (1159) and the README `Tests` badge moved 1158 -> 1159. Largest own file `modules/Frame.lua`, 1299 lines.
