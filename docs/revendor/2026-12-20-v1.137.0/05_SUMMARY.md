# Summary: LibKa0s v1.135.0 -> v1.137.0

- **Tag:** v1.135.0 -> v1.137.0 (local tag, commit `3a37d229`), base from the CLAUDE.md provenance line; v1.136.0 was never vendored. Per-file minors in 01_DELTA.md 3c: seven new files (Stepper, ForeverDBCreatures, ForeverDBLoad, WidgetsSearchBox, WidgetsLoading, WidgetsVirtualList, DebugLogTiming), sixteen moved minors, kit 76 -> 78. No skew, no removed file.
- **Span bundle / base correction:** none.
- **Delivered free (class A):** Skin 20 paints only shown frames; the font preload no longer loads every face in a settings show's frame; the skin picker's first open is cheaper; the diagnostics header names Stepper.
- **Contract blockers, all fixed in the re-vendor commit:** the DebugLog stub gains `CancelReport` and the five timing members; the Options stub gains `ViewSwitch` and `ForgetTabs`; `tests/loader.lua` loads the seven new files; `tests/test_disabled.lua`'s survey skips the library's shared frames (ForeverDBLoad's file-load `PLAYER_ENTERING_WORLD` frame, the Stepper idle frame); `tests/run.lua` declares `test_foreverdb_loads`.
- **Icons:** `LibKa0s icons:` line kept (16 names); the prune left the shipped set exactly as before (no icon added or removed against master). No provenance split. README credits unchanged. No dead stub mirror (`__releaseChrome` absent).
- **Adopted in this bundle:** nothing; adoptions are PL-R-WhatGroup's (03_DECISIONS.md).
- **Declined:** none filed; the n/a candidates are recorded as deferred, out of scope for this run.
- **Gate:** `ka0s-bounded lua tests/run.lua` 1212 passed, 0 failed, 1 skipped (1213); `--jobs auto` the same; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 81 files; `ka0s-bounded lua tests/perf.lua` exit 0; seed unittests OK. Retail-only addon: the default kit profile only.
