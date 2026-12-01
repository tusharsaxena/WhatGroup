# 05 Summary

- The tag moved from v1.113.0 to v1.124.0. The base comes from the CLAUDE.md provenance line, and the payload before the copy matched v1.113.0. The kit moved from revision 60 to 68. Twelve existing files moved a minor and 23 files are new (01_DELTA.md 3c). No floor rose and there is no cross-major skew.
- Diffs: before the prune, `diff -r --strip-trailing-cr` and `diff -r` of both payloads against the v1.124.0 extract were empty. The tag's `tools/prune-icons.lua` then kept the 14 declared icons and removed 362 sound files (no `LibKa0s sounds:` line, which means none). After the prune, the only lines left are `Only in <extract>/LibKa0s/media/icons...` and `.../media/sounds...`. No file was removed upstream.
- Span bundle: `docs/revendor/2026-12-01-v1.109.0-v1.113.0/` (v1.109.0, v1.112.0, v1.113.0). Base correction: none.
- Contract changes: none under anything this addon supplies (it has no `__Attach*` site). Three blockers were fixed in the re-vendor commit:
  1. The `test_toc_paths` kit suite entry in `tests/run.lua`.
  2. The 23 new files in `tests/loader.lua`'s XML-ordered list, which also drops the stale "nothing adopts Tooltip" comment.
  3. The five `O.IconChooser*` members on `tests/test_surface_parity.lua`'s Options ignore list.
- `LibKa0s icons:` line: kept. No provenance split, no README provenance line, credits unchanged (same icon set). Dead stub mirrors: none.
- Gate (a Retail-only addon, so one client):
  - `ka0s-bounded lua tests/run.lua`: 1143 passed, 0 failed, 1 skipped, 1144 total.
  - `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 79 files.
  - `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`: 26 tests OK.
  - The largest own file is modules/Frame.lua at 1286 lines, under the 1500 cap.
- README Tests badge: still reads 1141, and this commit leaves it alone. The re-vendor edits only the README provenance line and credits; M3 sync-docs owns the badge.
- Candidates and adoptions: milestone M2 adds `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md` to this bundle. The run decided them upfront (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`).
