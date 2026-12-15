Delta: LibKa0s v1.133.0 -> v1.134.0

Written before the copy. The payload comes from the tag, never from the sibling tree: `git -C ../LibKa0s archive v1.134.0 LibKa0s testkit tools`, tag object `e977ef52`, commit `a7d4b3a8`. The tag is **local only** (`git -C ../LibKa0s ls-remote --tags origin v1.134.0` prints nothing): it was cut on LibKa0s's `feat/2026-12-15-fade-fold-marker` and is pushed only at that run's finalize. The run is item FF-1 of Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/` (M2), on WhatGroup's `feat/2026-12-15-fade-fold-marker`, following `/dev-copilot:wow-revendor-libka0s` (dev-copilot 2.30.0) with no owner interview (the run's plan decides the adoption) and no GitHub writes.

## Step 0 Pre-flight
- Newest single-tag bundle: `2026-12-14-v1.133.0`, line 1 `Delta: LibKa0s v1.132.0 -> v1.133.0`; its re-vendor commit `cf72b52` names v1.133.0 and its parent names v1.132.0. Result: ok, no base correction.

## 3a Base
- `grep -n '[Bb]undles' CLAUDE.md` -> `52:Bundles [LibKa0s](https://github.com/tusharsaxena/LibKa0s) v1.133.0 (MIT).`
- `git log -1 --format=%h -- libs/LibKa0s tests/_kit` -> `cf72b52` ("RV133-WG: re-vendor LibKa0s v1.133.0"). The two agree.
- `diff -rq --strip-trailing-cr <v1.133.0 extract>/LibKa0s libs/LibKa0s` lists only `Only in <extract>/LibKa0s/media/...` lines (undeclared icons and the voice packs); `diff -rq <v1.133.0 extract>/testkit tests/_kit` is empty. The payload matches the claimed tag.
- Range: `git -C ../LibKa0s log --oneline v1.133.0..v1.134.0` gives `dae90103` (LK-139 docs), `c0f12ea0` (the issue-batch merge), `dad7f028` (LK-FOLD), `0605e005` (LK-FADE), `c3d7a6a8` (LK-REV), `fda63234`, `c80e28ef` and `a7d4b3a8` (LK-REL). `git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s testkit tools`: 15 files changed, 932 insertions(+), 44 deletions(-).

## 3b/3c Per-file minors
Command: 3c's loop over the tag's `LibKa0s/LibKa0s.xml`. Rows that differ:

| File | Old | New |
|---|---|---|
| `WidgetsFade.lua` | (new) | `FADE_MINOR = 1` |
| `WidgetsHeader.lua` | `HEADER_MINOR = 5` | 6 |
| `WidgetsCopyWindow.lua` | `COPY_MINOR = 8` | 9 |
| `DebugLog.lua` | `MINOR = 24` | 25 |
| `ExportWindow.lua` | `WINDOW_MINOR = 1` | 2 |
| `OptionsAppearance.lua` | `APPEARANCE_MINOR = 8` | 9 |
| `OptionsSkinPicker.lua` | `PICKER_MINOR = 13` | 14 |
| `IconBrowser.lua` | `BROWSER_MINOR = 4` | 5 |
| `PerfPanel.lua` | `PANEL_MINOR = 14` | 15 |
| `SimPanelRender.lua` | `RENDER_MINOR = 7` | 8 |
| `WaypointArrow.lua` | `MINOR = 4` | 5 |

One file new (`WidgetsFade.lua`, after `WidgetsFramePick.lua` in the XML), none removed, no new major. 3b: the constants in `libs/LibKa0s/*.lua` agreed with the v1.133.0 claim.

## 3d Diffs
Before the copy: the eleven files above differ or are new, plus the undeclared icons and voice packs. No `Only in libs/LibKa0s` line. Kit: `framework.lua`, `mock_base.lua`, `README.md` differ.

## 3e Consumption map
`grep -rnoE 'LibStub\("LibKa0s-[A-Za-z]+-1\.0", true\)' . --include='*.lua' | grep -v '/libs/\|/tests/'`: unchanged from the v1.133.0 bundle. Widgets is consumed (`modules/FrameLayout.lua:63`, `:130`), Options (`settings/OptionsSetup.lua:17`), DebugLog (`core/DebugLogSetup.lua`). The moved minors under them: the new fader, the Options fade rows, and the library windows this addon opens (the debug console and its copy window, the skin picker), which now fade.

## 3f Kit revision
`Kit.VERSION` 75 -> 76 (`mock_base.lua` sets `LIBKA0S_FADE_MODE = "instant"`). Both payloads move together; the pairing rule holds by construction.

## 3g Contract delta
- **Library windows fade and answer logically** (DebugLog 25, CopyWindow 9, ExportWindow 2, PerfPanel 15, SimPanelRender 8, WaypointArrow 5, IconBrowser 5, OptionsSkinPicker 14): `IsShown` on the console, the perf panel and the sim panel is false from the start of a fade-out. This addon reads the console's state only through `DL:ConsoleCheckbox()` (`settings/Schema.lua:445`), the library's own pair, and the headless mock runs fades instantly, so no host site reads a stale answer. Not a blocker.
- **Blocker: `tests/loader.lua`'s explicit LibKa0s list** must carry `WidgetsFade.lua` in XML order (after `WidgetsFramePick.lua`), or the loader's XML-order check fails and Widgets lacks the fader. Fixed in the re-vendor commit.
- **Blocker: the Options degradation stub** (`settings/OptionsSetup.lua`) must carry `FadeRows` (OptionsAppearance minor 9), or `tests/test_surface_parity.lua` goes red. Fixed in the re-vendor commit, answering `{}` (no library, no rows). `FadeDefaults` and `WINDOW_STRINGS` are checked by the parity case after the copy; any found missing is stubbed the same way.

## 3h Unrecorded vendored tags
None: the listing's `grep -vxF -f recorded vendored` printed nothing.

## 3i Icon declaration
`LibKa0s icons:` (CLAUDE.md:53) unchanged: `git -C ../LibKa0s diff --stat v1.133.0 v1.134.0 -- LibKa0s/media` is empty and no surface this addon wires draws a new icon. The prune runs from the tag's `tools/prune-icons.lua` after the copy.

## 3j Tests that assume the whole icon folder
`tests/test_mediasetup.lua` reads the catalog and the shipped folder against the declaration, unchanged since v1.133.0; no blocker.

## Standard
Refreshed to v2.133.0 (local tag in `../WowAddonStandards`, branch `feat/2026-12-15-fade-fold-marker`) as `/dev-copilot:wow-revendor-standards` would. The three-place reference (TOC `## X-Standard`, the README badge, the `CLAUDE.md` compliance line) names the standard by URL and carries no version, so it already matches. The vendored Retail quirks block (`docs/midnight-quirks.md` lines 6-324) is byte-equal, line endings aside, to `standards/standards/client-quirks.md` at v2.133.0 (`diff` empty), so it is restamped v2.129.0 -> v2.133.0 and nothing inside the markers moves.
