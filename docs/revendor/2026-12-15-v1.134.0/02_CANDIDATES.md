# Candidates: LibKa0s v1.133.0 -> v1.134.0

Sources: the CHANGELOG `## v1.134.0` block, `docs/api/Widgets/` and `docs/api/Options/` at the tag, and the run's host brief (Ka0sAddonsCommonTasks `docs/2026-12-15-FADE_AND_FOLDED_MARKER/plan-data/api-brief.md`).

## A. Reached the addon on the copy (delivered, not offered)
- **A1, the library windows fade:** the debug console, its copy window and the first-run skin picker (fade in only) fade with the defaults from the copy on, and with this addon's own settings once it registers them (B1).

## B. Host change required
- **B1, the fade config and the General > Window tab (LibKa0s#98, plan calls C1, C2):** `W.RegisterFade` with the profile's `window` table, the three `O.FadeRows{ base = "window" }` rows on a Window tab, defaults in `defaults/Profile.lua`. Decided by the run (C8). Lands as FF-2.
- **B2, the popup through the fader (C3-C5, C8):** `WhatGroupFrame` parents the secure teleport button, so it is protected: it fades in only and hides at once, and the existing combat soft-hide stays as it is. Decided by the run (C8). Lands as FF-2.
- **B3, the fold's mode marker (WidgetsHeader minor 6, C6):** not a candidate. The popup has no `W.Fold` (carved out by ruling D7 of the 2026-12-13 minimize rollout) and no hand-built folded mode word; FF-3 records the skip.

## C. Whole-module adoption
None.
