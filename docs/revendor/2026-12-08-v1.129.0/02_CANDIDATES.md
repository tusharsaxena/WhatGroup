# 02 Candidates

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.124.1..v1.129.0` (69 commits), the tag's `CHANGELOG.md` blocks v1.125.0 to v1.129.0 (each block's *What a consumer owes* line), LibKa0s `docs/adoption-prompt.md`'s majors index (*Do not hand-roll* column), and the `Since` markers in the API docs named in 01_DELTA.md 3g. The run's spec (01_SPEC.md §6) pre-decides the mandated items; the lead's standing rule decides the rest (adopt a clear win: retires host code or a deviation, no behavior regression, testable headlessly).

## Class A: delivered on the copy, not offered

- Secret-safe number readers: Core `positive` (Core minor 21), WidgetsDragHandle `dhNumber` (minor 19), Toast `positive` (minor 5). The popup's resize and header marks read through Core and Widgets.
- `W.HeaderButtons` (WidgetsHeader minor 4): with no tint set, a mark rests in `icon.tint` as before.
- Hygiene minors with no member change: Lifecycle 4, Schema 4, Launcher 12, Bus 3, SkinAce 10, WidgetsCopyWindow 8 (the debug console's Copy window), DebugLogDiagnostics 17.
- Test kit 72: `M.__fire` walks only the fired event's registrations (LIB-ORB-3), cheaper in every suite.

## Class B: host change required

| # | Surface | Evidence | Files it would touch | Blast radius | Recommendation |
|---|---|---|---|---|---|
| B1 | `O.SkinNoticeArm(spec, store, opts)` (OptionsSkinPickerQueue minor 2) | CHANGELOG v1.129.0 *The skin notice's combat retry, owned by the library (LIB-PCS-25)*; `libs/LibKa0s/OptionsSkinPickerQueue.lua` doc block above `lib.__AttachSkinNoticeArm` | `core/SkinSetup.lua` | Replaces host code (the hand-rolled `NOTICE_RETRY` block) | **Mandated** (01_SPEC.md §6, LIB-PCS-25); adopt with `schedule`/`cancel` on the addon's AceTimer so WHG-2's stand-down cancel holds |
| B2 | Facade `S.Escape(token, text)` (Skin minor 19) | CHANGELOG v1.129.0 *A color token's inline escape (LIB-TC-35)*; `docs/api/Skin/version-19.1.28.11.20.19.2.1.21.1.4.10-docs.md` | `modules/FrameSkin.lua`, `core/SkinSetup.lua` | Replaces host code: `NS.SkinEscape`, whose one call site is the popup title | Adopt: retires the helper with the same bytes, and the degraded facade answers it (01_DELTA.md) |
| B3 | `O.TextRow{gapBelow}` / `O.Section{gapAbove}` (OptionsWidgets minor 47) | CHANGELOG v1.129.0 *A note's gap below it (ISS-LK127)*; issue-LK-127 lists WhatGroup clean | none | Additive | Mandated where a site exists; none here, so inapplicable (decline) |
| B4 | Function tooltips (OptionsWidgets minor 47) | CHANGELOG v1.129.0 *Function tooltips (ISS-LK133)* | `settings/Schema.lua` | Additive | Decline: every tooltip is static |
| B5 | `lib.CreateMediaPicker` (OptionsMedia minor 5) | CHANGELOG v1.129.0 *A public media picker (LIB-LKST-17)* | none | Additive | Decline: no host picker |
| B6 | Slash `isPerfHeld` (Slash minor 24) | CHANGELOG v1.129.0 *The perf-hold refusal* | `settings/Slash.lua` | Additive | Decline: Perf declined, so no perf hold |
| B7 | Sim `d.panel.onShown`, `d.panel.close` (Sim 7, SimPanel 12, SimPanelRender 5) | CHANGELOG v1.129.0 *The step window says when it is shown*, *A pinned step panel* | none | Additive | Decline: no Sim panel (only `Sim.Sample`) |
| B8 | DebugLog `unchangedSuffix` (DebugLogGates minor 2) | CHANGELOG v1.129.0 *The change gate counts what it held back* | `core/DebugLogSetup.lua` | Additive, wording change | Decline: no host counter to retire |
| B9 | `Core.PixelStop`, `Footer{pixelStopAt}` (CorePixel 3, Widgets 32) | CHANGELOG v1.129.0 *The pixel watch stops where the host says* | none | Additive | Decline: no Footer, no foreign parent |
| B10 | `place.width` (WidgetsDragPlace minor 3) | CHANGELOG v1.129.0 *The width a placed handle takes* | none | Additive | Decline: not a place host |
| B11 | IconBrowser `req.fileIdOnly`, `onPickerOpen/onPickerClose`; OptionsIconChooser 2 | CHANGELOG v1.129.0 *The icon browser: a FileDataID-only request and a pool-safe swatch picker* | none | Additive | Decline: no icon choice |
| B12 | WidgetsHeader `btn:SetTint` (minor 4, v1.126.0) | CHANGELOG v1.126.0 *A header mark's rest tint* | `modules/FrameLayout.lua` | Additive | Decline: no host tint to retire |
| B13 | Kit `M.__hooks()` / `M.__fireHooks()` (revision 72) | CHANGELOG v1.129.0 *Test kit: a cheaper M.__fire, and one-way registrations recorded* | `tests/wow_mock.lua` | Replaces test code | Decline: the mock's call-through `hooksecurefunc` would be replaced by a recorder that does not call through |

## Class C: whole-module

| # | Major | Recorded premise | Recommendation |
|---|---|---|---|
| C1 | `LibKa0s-Export-1.0` (new) | none before; the addon has no table view | Decline |
| C2 | `LibKa0s-Recipes-1.0`, `GatherNodes` (new at v1.127.0) | none before; no professions data | Decline |

Already settled, premise unchanged, not re-offered: Perf, Bus, Item, Pool (`docs/adoption-declines.md`); and the majors the harness comments as not adopted (TooltipBlock, ForeverDB, Verdict, Toast, Feed, Callout, WaypointArrow, Glow, Role, Charts), whose v1.129.0 moves are hygiene or other hosts' items.
