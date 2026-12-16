# Candidates: LibKa0s v1.134.0 -> v1.135.0

Sources: the CHANGELOG `## v1.135.0` block, `docs/api/Core/version-22.3-docs.md` at the tag, and the run's brief (Ka0sAddonsCommonTasks `docs/2026-12-15-OWNER_FEEDBACK_ROUND8/plan-data/grip-brief.md`).

## A. Reached the addon on the copy (delivered, not offered)
- **A1:** nothing visible. The library windows this addon opens (the debug console, its copy window) have no lock and are unchanged.

## B. Host change required
- **B1, `MakeResizable`'s `isLocked` and the grip sync (Core 22, WidgetsHeader 7, Widgets 33):** not applicable. WhatGroup builds no resize grip of its own (no `MakeResizable`, `opts.resize`, `StartSizing`, `SetResizable`, `gripShown` or `SetGrip` outside `libs/` and `tests/_kit/`); its one window, the group info popup, is fixed size. The brief lists it under "no grip of their own: re-vendor only". R8B-GRIP records the skip.

## C. Whole-module adoption
None.
