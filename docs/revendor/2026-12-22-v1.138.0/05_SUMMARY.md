# Summary: LibKa0s v1.137.0 -> v1.138.0

- **Tag:** v1.137.0 -> v1.138.0 (local tag, commit `7ad5fbc1`), base from the CLAUDE.md provenance line. Per-file minors in 01_DELTA.md 3c: six new files (CoreIcon, TooltipBlockRoles, WaypointArrowProvider, SkinPaintTitle, WidgetsReorderPool, WidgetsVirtualBand), the new `LibKa0sForever.xml`, 28 moved minors, kit 78 -> 81. No skew, no removed file.
- **Span bundle / base correction:** none.
- **Delivered free (class A):** the bounded popup title (#140), the teleport icon's 0.08 crop through `S.IconBorder`, kept settings bodies (#160).
- **Contract blockers (fixed in the re-vendor commit):** the explicit load list in `tests/loader.lua` (six Forever files out, six new files in); `H.KeepProbe` in the Options stub; the popup title's bounded two-anchor lay in `tests/test_frame_skin.lua`; the teleport icon crop re-pinned 0.07 -> 0.08.
- **Declarations:** `LibKa0s icons:` kept (16 names); `LibKa0s forever: no.` added. Prune: 5824 undeclared icon files, 362 voice-pack files, 7 Forever files (`LibKa0sForever.xml` and its six). The TOC lists no `LibKa0sForever.xml`. No provenance split.
- **README credits:** unchanged (Open Iconic only, as before). No dead stub mirror.
- **Adopted:** none in this commit; the icon crop sites are adopted in IR-R-WhatGroup (adopt: this run).
- **Declined:** none filed. TooltipBlock roles, waypoint providers, stepped reports, ReorderPool, VirtualBand and the stepped export are deferred, out of scope.
- **Gate:** `lua tests/run.lua` 1219 passed, 0 failed, 1 skipped (1220); `--jobs auto` the same (16 shards); `luacheck .` 0 warnings / 0 errors in 82 files; `tests/perf.lua` exit 0; seed tests OK; no file over 1500 lines. Retail-only addon, so the default kit profile only.
