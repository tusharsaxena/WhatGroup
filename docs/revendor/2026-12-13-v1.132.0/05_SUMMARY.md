# Summary: LibKa0s v1.131.1 -> v1.132.0

- **Tag:** v1.131.1 -> v1.132.0 (local tag, commit `0c70eaf4`, not yet on origin). Base from `CLAUDE.md:52`, confirmed by the last payload commit `a5485ee` and by the payload matching the v1.131.1 extract. Step 0: ok.
- **Span bundle:** `docs/revendor/2026-12-13-v1.131.1-v1.131.1/` (one tag, v1.131.1, vendored in `a5485ee` with no bundle).
- **Minors moved:** SkinEUI 4 -> 5, WidgetsHeader 4 -> 5, WidgetsFramePick new at 1, OptionsTabs 18 -> 19, OptionsComposeMaster 2 -> 3, Perf 18 -> 19, Sim 8 -> 9; kit revision 74 -> 75. No file removed, no floor raised, no cross-major skew.
- **Free on the copy (class A):** the reworded Lock frame preview sentence (unused here), the kit's metatable-aware text recorder.
- **Contract blocker:** none. `tests/loader.lua` gained `WidgetsFramePick.lua` in the re-vendor commit (`ba3dcf6`).
- **Icons:** `LibKa0s icons:` kept (14 names). The prune printed `sounds none (no LibKa0s sounds: line); kept 0 file(s), removed 362`, the same undeclared set as before, so nothing under `media/` changed in git. No provenance split, no README credit change, no dead stub mirror, no README provenance line.
- **Copy:** `cp -r` of both payloads; `diff -r` of both against the extract was empty before the prune. No `Only in libs/LibKa0s` line, so nothing deleted by hand.
- **Adopted:** LibKa0s#138's check, `tests/test_real_name.lua` (four cases). WhatGroup draws no player in test mode (its one person is `Sim.Sample`'s leader), so no `SampleYou` swap was needed, and the suite keeps it so.
- **LibKa0s#135 WhatGroup rows:** TS-SF-1 done and RV130-SF-1 done (`3d9cafc`); TS-3 (`/wg test long`) built in the same commit, as TS-SF-1's fix unblocks it.
- **Declined:** WidgetsHeader `spec.minimize` / `W.Fold`, `W.FramePick`, OptionsTabs `muted`, SkinEUI checkbox keys; Sim `SampleYou` not needed. Each is a row in `docs/adoption-declines.md`; no GitHub issue (this addon's rule).
- **Skipped or unreached:** nothing.
- **Smoke rows:** new TEST-17, TEST-18, SKIN-45; TEST-4 and TEST-10 amended, pass marks off.

## Gates (final tree)
| luacheck | Tests (Retail) | Seeds |
|---|---|---|
| 0/0, 80 files | 1191 passed, 0 failed, 1 skipped (1192) | OK (26) |

Before this run: 1183 passed. Eight new cases: four real-name, one value-anchor (TS-SF-1), one reset ordering (RV130-SF-1) and two for the `long` word (TS-3); the re-vendor itself added none. WhatGroup ships Retail only, so there is no Forever run. No tool was skipped.
