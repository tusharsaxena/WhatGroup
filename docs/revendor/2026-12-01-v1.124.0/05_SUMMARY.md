# 05 Summary

- The tag moved from v1.113.0 to v1.124.0. The base comes from the CLAUDE.md provenance line, and the payload before the copy matched v1.113.0. The kit moved from revision 60 to 68. Twelve existing files moved a minor and 21 files are new (01_DELTA.md 3c). No floor rose and there is no cross-major skew.
- Diffs: before the prune, `diff -r --strip-trailing-cr` and `diff -r` of both payloads against the v1.124.0 extract were empty. The tag's `tools/prune-icons.lua` then kept the 14 declared icons and removed 362 sound files (no `LibKa0s sounds:` line, which means none). After the prune, the only lines left are `Only in <extract>/LibKa0s/media/icons...` and `.../media/sounds...`. No file was removed upstream.
- Span bundle: `docs/revendor/2026-12-01-v1.109.0-v1.113.0/` (v1.109.0, v1.112.0, v1.113.0). Base correction: none.
- Contract changes: none under anything this addon supplies (it has no `__Attach*` site). Three blockers were fixed in the re-vendor commit:
  1. The `test_toc_paths` kit suite entry in `tests/run.lua`.
  2. The 21 new files in `tests/loader.lua`'s XML-ordered list, which also drops the stale "nothing adopts Tooltip" comment.
  3. The five `O.IconChooser*` members on `tests/test_surface_parity.lua`'s Options ignore list.
- `LibKa0s icons:` line: kept. No provenance split, no README provenance line, credits unchanged (same icon set). Dead stub mirrors: none.
- Gate (a Retail-only addon, so one client):
  - `ka0s-bounded lua tests/run.lua`: 1143 passed, 0 failed, 1 skipped, 1144 total.
  - `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 79 files.
  - `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`: 26 tests OK.
  - The largest own file is modules/Frame.lua at 1286 lines, under the 1500 cap.
- README Tests badge: the re-vendor commit left it at 1141. RV124A-WG sets it to 1149/1149.
- Candidates and adoptions (milestone M2, decided upfront in Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`): three candidates, all adopted in one item, RV124A-WG (02_CANDIDATES.md, 03_DECISIONS.md, 04_EXECUTION_PLAN.md):
  - `placeor`: the teleport tooltip places through Tooltip minor 2's `PlaceOr`, follows late growth through `FollowGrowth`, and the leave hides it only while the button owns it (`HideFor`). The `placeTeleportTip` wrapper is retired, and the library-absent arm stays.
  - `headerart`: the lock mark repaints through WidgetsHeader minor 3's `SetArt`, so `GetArt` follows the face. The `SetTexture` path stays as the fallback.
  - `keybindmock`: the keybind cases pass their mock to `Kit.keybindThroughTab` (kit revision 68), and the harness's write to `Kit.__exposedMock` is gone.
  - Declined: none. No icon is newly drawn, and no issue is filed.
- RV124A-WG gate: `ka0s-bounded lua tests/run.lua` 1149 passed, 0 failed, 1 skipped, 1150 total; `ka0s-bounded luacheck .` 0 warnings / 0 errors in 79 files; seed unittest 26 OK; the largest own file is modules/Frame.lua at 1299 lines; `tests/perf.lua` runs (recorded only). `docs/test-cases.md` is regenerated and now lists `test_toc_paths`, which the M1 review found missing.
- Smoke owed: TELE-10 and POPUP-16 (`docs/smoke-tests.md`).
