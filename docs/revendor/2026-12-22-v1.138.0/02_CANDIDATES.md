# Candidates: LibKa0s v1.137.0 -> v1.138.0

Sources: the tag's `CHANGELOG.md` block v1.138.0 and the `Since` markers in the tag's `docs/api/`. The run's plan (Ka0sAddonsCommonTasks `docs/2026-12-21-IS_REDESIGN_LK140/04_EXECUTION_PLAN.md`, M3 adoption matrix) gives WhatGroup "Re-vendor and icons only", plus #140 and #160 through the library.

## A. Delivered on the re-vendor alone
- **#140 bounded header title** (SkinPaintTitle 1, SkinPaintExtras 20): the popup's centered title now stays centered while it fits and ends in an ellipsis before the header marks otherwise. No host change.
- **0.08 crop of the teleport icon** (CoreIcon 1, `S.IconBorder` default 0.08): the icon wears the 0.08 zoom through `S.IconBorder` with no host change.
- **#160 kept bodies** (Options 43, OptionsTabbed 5, OptionsScroll 15): the settings panel's bodies are kept across switches by the library.

## B. Host change required
| Candidate | Evidence | Touches | Recommendation | Blast radius |
|---|---|---|---|---|
| Move any hand-written crop of game icon art to `Core.CropIcon` / `Core.SetIcon`, and add the zoom floor (owner's R10/R11, spec §1.4) | CHANGELOG v1.138.0 line 17 ("To adopt (the owner's R18)") | `modules/`, `settings/` crop sites, if any | adopt: this run (IR-R-WhatGroup step 1) | Replaces host code |
| TooltipBlock roles (#142) | CHANGELOG v1.138.0 line 62 | none (no TooltipBlock use) | deferred, out of scope | Additive |
| Shared waypoint provider list (#141) | CHANGELOG v1.138.0 line 70 | none (no waypoints) | deferred, out of scope | Additive |
| Stepped diagnostics report opt-in (#154) | CHANGELOG v1.138.0 line 54 | `core/DebugLogSetup.lua` | deferred, out of scope (the plan lists WhatGroup for no #154 check; its report is short) | Additive |
| `ReorderPool` / `IsDragging()` (#161), `W.VirtualBand` (#162), stepped export job (#159) | CHANGELOG v1.138.0 lines 109, 130, 138 | none (no reorder list, band or export) | deferred, out of scope | Additive |

## C. Whole-module adoption
ForeverDB and Recipes are pruned (`LibKa0s forever: no.`); TooltipBlock, Export, Feed, IconBrowser and WaypointArrow stay unconsumed, settled as before in `docs/adoption-declines.md`. Nothing in v1.138.0 changes those premises.
