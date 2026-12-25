# Summary: LibKa0s v1.141.0 -> v1.142.0

- Base v1.141.0 (provenance line), new v1.142.0 (pushed tag, `5c3c73b7`). Minors: Toast 5 -> 6,
  Feed 5 -> 6 (FeedModel 9 -> 10, FeedInput 3 -> 4), Callout 8 -> 9 (CalloutSettings 7 -> 8),
  WaypointArrow 5 -> 6 (WaypointArrowSettings 3 -> 4); kit 81 unchanged.
- No span bundle, no base correction, no refresh file.
- Delivered for free: nothing visible (no moved major is consumed).
- Contract blockers: none.
- Declarations kept unchanged (icons 16 names, no sounds line, `forever: no.`); prunes removed the
  undeclared icons, 362 sounds and 8 Forever files as before; TOC unchanged; no provenance split;
  README credits unchanged; no dead stub mirrors.
- Adopted: nothing. Deferred: the four majors' new settings, to the next settings coverage pass.
- Gate (Retail only): `lua tests/run.lua` 1221 passed, 0 failed, 1 skipped (1222); `luacheck .`
  0/0 in 82 files; `lua tests/perf.lua` exit 0, 15 checks, 0 over. Test count unchanged, so the
  README badge and docs/test-cases.md need no edit.
