# 05 Summary

- The tag moved from v1.124.0 to v1.124.1. The base comes from the CLAUDE.md provenance line, and it agrees with the
  last payload commit, `d5dcee4`. The kit stays at revision 68. Eight files moved a minor: WidgetsDragPlace 1 to 2,
  Feed 3 to 4, FeedModel 5 to 6, FeedRow 4 to 5, FeedRowFit 1 to 2, FeedInput 2 to 3, FeedPreview 1 to 2 and
  Callout 6 to 7. No file was added or removed. The table is in 01_DELTA.md.
- Span bundle: none. Base correction: none.
- Delivered for free (class A): every `finite` number reader in WidgetsDragPlace, the six Feed files and Callout now
  asks `issecretvalue` before it compares, so a secret number no longer raises. This addon consumes only Widgets of
  those three majors, for `W.HeaderButtons`, which did not move.
- Contract blockers: none. No member, argument or return shape moved.
- The `LibKa0s icons:` line is kept as written (14 names). The prune removed the 362 Callout sound files the whole
  copy restored, because no `LibKa0s sounds:` line is present. After the prune, the only differences from the tag
  are `Only in <extract>/LibKa0s/media/icons...` and `.../media/sounds...`. No provenance split was needed.
- README credits: unchanged. Dead stub mirrors: none.
- Adopted: **none.** The release adds no surface, so there are no candidates and no 02, 03 or 04 file. Declined:
  none. No issue is filed.
- Re-pins: no test pins a Widgets, Feed or Callout minor or key. The provenance line `CLAUDE.md:50` rolls to v1.124.1.
- Gate (a Retail-only addon, so one client):
  - `ka0s-bounded luacheck .`: 0 warnings / 0 errors in 79 files.
  - `ka0s-bounded lua tests/run.lua`: 1149 passed, 0 failed, 1 skipped, 1150 total. The totals did not change, so
    `docs/test-cases.md` and the README badge stand.
  - `python3 -m unittest discover -s tools/seeds -p 'test_*.py'`: 26 tests OK.
  - The largest own file is `modules/Frame.lua` at 1299 lines, under the 1500 cap.
- Smoke: the re-vendor adds no check of its own.
