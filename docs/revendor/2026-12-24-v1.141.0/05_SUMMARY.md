# Summary: LibKa0s v1.140.1 -> v1.141.0

- Base v1.140.1 (provenance line), new v1.141.0 (pushed tag, `93ce128f`). Minors: ForeverDB 10 -> 11
  and the new ForeverDBSpots 1, both Forever-only and pruned; every shipped file unchanged.
- No span bundle, no base correction, no refresh file.
- Delivered for free: nothing visible.
- Contract blockers: none.
- Declarations kept unchanged (icons 16 names, no sounds line, `forever: no.`); Forever prune removed
  8 files; TOC unchanged; no provenance split; README credits unchanged; no dead stub mirrors.
- Adopted: nothing. Declined: `LibKa0s-ForeverDB-1.0` (row in `docs/adoption-declines.md`).
- Gate: Retail only: `lua tests/run.lua` 1221 passed, 0 failed, 1 skipped (1222); `--jobs auto` the
  same (16 shards); `luacheck .` 0/0 in 82 files; `lua tests/perf.lua` 15 checks, 0 over; seeds
  unittest 26 OK. README badge and docs/test-cases.md unchanged and in step.
