# Summary: LibKa0s v1.132.0 -> v1.133.0

- **Tag:** v1.132.0 -> v1.133.0 (local tag `3607ab4c`, commit `07813e50`, not yet on origin). Base from `CLAUDE.md:52`, agreeing with the last payload commit `ba3dcf6`. Step 0: ok.
- **Minors moved:** DebugLogWindow 5 -> 6; kit revision 75 unchanged. Nothing added or removed, no floor raised.
- **Free on the copy:** the debug console's stock minimize mark and its fold to the title bar (LK-139).
- **Blocker fixed in the commit:** the `LibKa0s icons:` line declares `expand` and `minimise` (16 names), so the prune keeps both faces; the draw-set test follows and the prose gate waives the catalog spelling in the two files that name it.
- **Re-pins:** none (no suite pins the console's minor, offsets, order or width).
- **Adopted:** nothing. The popup is carved out by ruling D7; `docs/frame.md` records it.
- **Smoke rows:** DIAG-34 (Result empty, owed on Retail).
- **Gates** (before the commit): `lua tests/run.lua` 1191 passed, 0 failed, 1 skipped (1192); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 80 files; seed tests 26 OK; largest source file 1321 lines.
