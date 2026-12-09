# Analysis — 20261209-220926

- **Addon:** WhatGroup 1.6.0
- **Verdict:** green
- **Commit:** a3d36b648fc3d3b678ac4c04c2c155efbc682c24 (feat/2026-12-09-addon-polish), clean
- **Previous run:** [`20261209-190953`](../20261209-190953/)

## Headline

All four suites pass, so the run and the commit are not blocked, and the two release-gate blockers the previous run named are gone. `combatGateFlipping` is back to 7.0 API calls per edge and 912.0 bytes per iteration, the `20261104-042405` figures, under its ceilings of 8 and 936 ([`perf.txt`](perf.txt)). No function is above CCN 15: max CCN is 15 and warnings are 0 ([`manifest.json`](manifest.json)). This is a non-release run labeled `release gate`, made to check the gate without a version bump or a tag. Nothing here blocks the next tag, apart from the release run that `/dev-copilot:bump-version` still owes, with its `## Preview and simulation data` section.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-190953 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 79 files | [`lint.txt`](lint.txt) | none: 79 files, still 0/0 |
| tests | pass | 1183 passed, 1 skipped, 0 failed, 1184 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +2 cases, the same skip |
| perf | pass | 8 scenarios, no failed assertion | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | `combatGateFlipping` 10.0 → 7.0 api/iter, 1712.0 → 912.0 bytes/iter; the other 7 hold in api/iter and bytes/iter |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | +33 NLOC, +7 functions; the averages hold; max CCN 17 → 15, warnings 1 → 0 |

**Complexity in full**, from `manifest.json`'s `suites.complexity`:

| Metric | Value |
|---|---|
| Total NLOC | 18272 |
| Functions | 2466 |
| Avg NLOC / function | 7.0 |
| Avg CCN | 1.9 |
| Max CCN | 15 |
| Avg tokens / function | 54.7 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 4 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**tests** passes with one skip, the same case as the previous run: the kit's diagnostics-contract arm for an addon that opts out of turning logging on ([`tests.txt`](tests.txt), the `SKIP` line). WhatGroup keeps the default, so the case above it holds the contract. The skip is counted in the total and not in `passed`. At the release gate it is not evaluated, and it does not count as a pass.

The other three suites pass cleanly. The complexity suite is sighted (`blindFiles` 0) and did not crash (`crashedFiles` 0).

This run was made under the Retail profile only. The roster's Clients value for WhatGroup is `retail`, so no Forever run is owed.

## What moved

This run measures `a3d36b6`, 3 commits past the previous row's `ef36a91`. The runner flagged the gap. Those commits are the previous run's own record (`cea90ab`) and the two release-gate fixes, AT-SF-1 (`be2dc27`) and AT-SF-2 (`a3d36b6`).

**lint: 0/0 held over the same 79 files** ([`lint.txt`](lint.txt)).

**tests: 1182 → 1184 (+2), 0 failed, the same 1 skip.** Two cases are new and one is extended. `tests/test_testmode.lua` gains *the strip is built on test mode's first start, not with the popup (AT-SF-1)*. `tests/test_libka0s.lua` gains *`/wg test` with an unknown word prints its usage, not the library-absent line*, and its degraded `/wg test on|off` case now also drives `test sparse` and `test SPARSE`. [`test-cases.md`](test-cases.md) is the authority on the list, and `docs/test-cases.md` at HEAD matches it.

**perf: `combatGateFlipping` recovered. The other seven held in api/iter and bytes/iter** ([`perf.txt`](perf.txt)). The previous run's analysis read the likely cause as the addon's own `placeBody`. Measured, it was not: a guard that skipped `placeBody` on an unchanged offset left the figures at 10.0 / 1712.0. The cost came from the library's title dock (`libs/LibKa0s/Widgets.lua`, `lib.DockTestStrip`), which hooks the window's `OnShow` and `OnHide` and re-anchors the strip on each through `placeTitle` (one `ClearAllPoints` and two `SetPoint`s), whether the strip is shown or not. That is the +3 per edge. `be2dc27` builds the strip on test mode's first start instead of with the popup, so a session that never uses test mode pays nothing. `showFrameRepeat` held at 19.0 api/iter and 1648.2 bytes/iter. `ms/iter` moved in every scenario, but [`perf.txt`](perf.txt) says timings are for orientation only.

**complexity: max CCN 17 → 15, warnings 1 → 0.** `a3d36b6` moved `runTest`'s four mode verbs into a table (`TEST_MODE_VERBS`) and its usage lines into `testUsage`. In [`complexity.txt`](complexity.txt) `runTest@389-398` is CCN 8 and `testUsage@382-387` CCN 1. The functions at CCN 15 are `encode@343-373` in `tests/perf.lua` and `trackedMarkdown@137-162` in `tests/test_doc_structure.lua`. Both were there before and neither is above the line. NLOC 18239 → 18272 and functions 2459 → 2466, with avg NLOC 7.0, avg CCN 1.9 and avg tokens 54.7 unchanged. There are no blind or crashed files.

**Band files: 4, none over the cap, none newly crossed.** `tests/test_libka0s.lua` moved 1117 → 1135 with the two `runTest` cases. `core/WhatGroup.lua` (1251), `modules/Frame.lua` (1320) and `tests/test_panel.lua` (1107) did not move. All four are under their re-check triggers.

## Complexity watch list

**Functions warned on (CCN > 15):**

None. `runTest`, the previous run's **Peel next** at CCN 17, is CCN 8 after `a3d36b6`.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/WhatGroup.lua` | 1251 | Accepted, with a trigger, carried. Tracked under the `layout-§1`, `automated-tests-§4` row of `docs/ARCHITECTURE.md`'s `## Documented deviations`. Under its 1450 trigger |
| 1000–1500 (on notice) | `modules/Frame.lua` | 1320 | Accepted, with a trigger, carried. Same deviation row; under its 1450 trigger |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1135 | Accepted, carried. Case count, not tangle; 1 of 3 release runs; re-check at 1300 |
| 1000–1500 (on notice) | `tests/test_panel.lua` | 1107 | Accepted, carried. Case count, not tangle; 0 of 3 release runs; re-check at 1300 |

The runner carried every disposition forward and left no cell blank ([`../RESULTS.md`](../RESULTS.md) has the full text). This is not a release run, so no shelf-life count moved.

## Actions

1. **Upstream, new here: the title dock re-anchors a hidden strip.** In `libs/LibKa0s/Widgets.lua`, `lib.DockTestStrip` watches the window's `OnShow`, `OnHide` and `OnSizeChanged` and calls `place` on each, even while the strip is hidden. After `be2dc27`, WhatGroup pays that cost only once test mode has started in a session. After that, every popup show and hide adds three anchor calls until `/reload`, which `combatGateFlipping` does not measure. The fix belongs in LibKa0s (place a title-docked strip only while it is shown, or on its own `OnShow`) and would reach this repo on a re-vendor. `libs/` is not edited here. This has no deviation ID or issue yet.
2. **The release run.** The next tag still needs `/dev-copilot:bump-version`'s `--release` run, with its `## Preview and simulation data` section. This run does not stand in for it.
