# Summary: LibKa0s v1.139.0 -> v1.139.1

- **Tag:** v1.139.0 -> v1.139.1 (local tag, commit `b3686ebf`), base from the CLAUDE.md provenance line;
  kit revision 81 unchanged. One file moved: WidgetsSearchBox 1 -> 2. No cross-major skew, no span
  bundle, no base correction.
- **Declarations:** `LibKa0s icons:` (16 names) and `LibKa0s forever: no.` kept. The prune kept the 16 declared icons (18 files), removed the 5824 undeclared icon files, the 362 sound files (no sounds line) and the 7 Forever-only files (forever no), as at v1.139.0; nothing tracked moved but `WidgetsSearchBox.lua`. No README credit change, no dead stub mirror.
- **Delivered free (class A):** the search box's re-fire loop is gone (FU-LK-SBLOOP). WhatGroup draws no search box, so the fix changes nothing on its screens; the copy keeps it on the tag the collection carries.
- **Blockers:** none (3g).
- **Adopted / declined:** none; no issue filed.
- **Gate:** Retail only (the roster's Clients): `ka0s-bounded lua tests/run.lua` 1221 passed, 0 failed, 1 skipped (1222); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 82 files; `ka0s-bounded lua tests/perf.lua` exit 0 (15 budget checks, 0 over); the 1500-line cap holds (largest `modules/Frame.lua`, 1392).
