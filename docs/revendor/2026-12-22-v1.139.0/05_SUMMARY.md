# Summary: LibKa0s v1.138.0 -> v1.139.0

- **Tag:** v1.138.0 -> v1.139.0 (local tag, commit `d4f23162`), base from the CLAUDE.md provenance line. Per-file minors in 01_DELTA.md 3c: one new file (`ExportChat.lua`), seven moved minors (TooltipBlock 5, TooltipBlockRoles 2, WidgetsReorder 9, WidgetsReorderPool 2, WidgetsVirtualBand 2, ExportWindow 4, OptionsTabbed 6), kit 81 unchanged. No skew, no removed file.
- **Span bundle / base correction:** none.
- **Delivered free (class A):** the VirtualBand re-entry fix and the TooltipBlock role-font guard, neither drawn by WhatGroup.
- **Contract blockers (fixed in the re-vendor commit):** `tests/loader.lua` loads `ExportChat.lua` after `ExportWindow.lua`; the Options degraded stub in `settings/OptionsSetup.lua` gains `KeepOwn` and `KeepDefer` (the surface-parity case was red without them).
- **Declarations:** `LibKa0s icons:` kept (16 names); `LibKa0s forever: no.` kept. Prune: the undeclared icons, the voice packs and the 7 Forever files removed again after the whole copy; 18 icon-folder files kept (16 icons, CREDITS, the Open Iconic licence). No provenance split.
- **README credits:** unchanged (Open Iconic only). No dead stub mirror.
- **Adopted:** none.
- **Declined:** none filed. Pool extensions, KeepOwn/KeepDefer and the export chat send are deferred, out of scope.
- **Gate:** `lua tests/run.lua` 1221 passed, 0 failed, 1 skipped (1222); `--jobs auto` the same (16 shards); `luacheck .` 0 warnings / 0 errors in 82 files; `tests/perf.lua` exit 0; seed tests OK (26); no file over 1500 lines (largest `modules/Frame.lua` 1392). Retail-only addon, so the default kit profile only.
