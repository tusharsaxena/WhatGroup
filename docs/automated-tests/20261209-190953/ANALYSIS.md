# Analysis — 20261209-190953

- **Addon:** WhatGroup 1.6.0
- **Verdict:** amber
- **Commit:** ef36a91fb30397545ddb58fca7dcb66ca444fa0f (feat/2026-12-09-addon-polish), clean
- **Previous run:** [`20261104-042405`](../20261104-042405/)

## Headline

Lint and tests pass, so the run and the commit are not blocked. `perf` **fails**: two of its pinned assertions tripped on `combatGateFlipping`, which now makes 10.0 API calls per combat edge (ceiling 8) and allocates 1712.0 bytes per iteration (ceiling 936) ([`perf.txt`](perf.txt)). One function, `runTest` in `settings/Slash.lua`, crossed CCN 15 (17). Neither gates the commit, but both gate the tag, and both need action before the next release. A bisect puts the perf regression at `4dc5bf8` (TS-1, test mode's amber strip).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261104-042405 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 79 files | [`lint.txt`](lint.txt) | +2 files (`tests/test_frame_header.lua`, `tests/test_frame_tooltip.lua`), still 0/0 |
| tests | pass | 1181 passed, 1 skipped, 0 failed, 1182 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +82 cases, same skip |
| perf | **fail** | 8 scenarios, 2 assertions failed | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | `combatGateFlipping` 7.0 → 10.0 api/iter, 912.0 → 1712.0 bytes/iter; the other 7 hold in api/iter and bytes/iter |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | +1506 NLOC, +184 functions; avg CCN holds; max CCN 15 → 17, warnings 0 → 1 |

**Complexity in full**, from `manifest.json`'s `suites.complexity`:

| Metric | Value |
|---|---|
| Total NLOC | 18239 |
| Functions | 2459 |
| Avg NLOC / function | 7.0 |
| Avg CCN | 1.9 |
| Max CCN | 17 |
| Avg tokens / function | 54.7 |
| Warnings (CCN > 15) | 1 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 4 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**perf** is a regression, not a pre-existing condition. [`perf.txt`](perf.txt) reports two failed assertions: *a flipping combat transition made 10.0 API calls/edge, over its measured 7 (+1)*, and *combatGateFlipping allocated 1712.0 bytes/iter, over its 936-byte ceiling*. The previous run measured 7.0 and 912.0 on the same scenario ([`../20261104-042405/perf.txt`](../20261104-042405/perf.txt)). The run was bisected outside the repo across the 120 commits from `a76ac32` to `ef36a91`, running `tests/perf.lua` from a `git archive` of each probe. `86704c3` still measures 7.0 / 912.0. The first commit that trips both assertions is `4dc5bf8` (*TS: test mode's amber strip under the popup's title bar (TS-1)*). That commit docks LibKa0s-Widgets-1.0's TestStrip on the popup with an `onOffset` callback that runs `placeBody` (`modules/FrameLayout.lua`), which does a `ClearAllPoints`, two `SetPoint`s and `Look.AnchorTeleport()`. The library re-tells the offset when the docked window shows or hides (`libs/LibKa0s/Widgets.lua`, `tellOffset`). The likely cause is that every combat-gate show or hide now re-places the body even when test mode is off. Three API calls per edge matches the +3. That mechanism is a reading of the code and has not been measured on its own. The `perf` suite does not gate the commit, but it does gate the tag (`automated-tests-§3`).

**tests** passes with one skip, the same case as the previous run: the kit's diagnostics-contract arm for an addon that opts out of turning logging on ([`tests.txt`](tests.txt), the `SKIP` line). WhatGroup keeps the default, so the case above it holds the contract. The skip is counted in the total and not in `passed`, and at the release gate it is not evaluated rather than passed.

**complexity** passes as a suite (it is sighted, `blindFiles` 0, and did not crash, `crashedFiles` 0), with one function newly above CCN 15. See the watch list below.

This run was made under the Retail profile only. The roster's Clients value for WhatGroup is `retail`, so no Forever run is owed.

## What moved

This run measures `ef36a91`, 120 commits past the previous row's `a76ac32`. The runner flagged the gap: the newest bundle was 120 commits behind HEAD. Between them: LibKa0s re-vendors from v1.89.0 to v1.130.0 (kit revision 73), with the surfaces adopted on the way (header buttons, the popup's lock mark, Tooltip placement, the shared sample tank, `O.RefuseInCombat`), the WHG-1 to WHG-18 review fixes, the settings rework (SR), the test-mode audit fixes (TS-1, the amber strip; TS-2, `/wg test sparse`), and the standard refresh to v2.129.0 with its doc syncs.

**lint: 0/0 held, over 77 → 79 files.** The two new files are `tests/test_frame_header.lua` and `tests/test_frame_tooltip.lua`. The `.luacheckrc` exclusions are unchanged (`../RESULTS.md`, `## Lint`).

**tests: 1100 → 1182 (+82), 0 failed, the same 1 skip.** The cases came with the header and tooltip adoptions (the two new test files), the settings rework, the WHG review fixes, TS-1 and TS-2, and the re-vendored kit suites. [`test-cases.md`](test-cases.md) is the authority on the list, and `docs/test-cases.md` at HEAD matches it.

**perf: one scenario regressed. The other seven held in api/iter and bytes/iter** ([`perf.txt`](perf.txt)). `combatGateFlipping` went 7.0 → 10.0 api/iter and 912.0 → 1712.0 bytes/iter (see above). `showFrameRepeat` held at 19.0 api/iter and 1648.2 bytes/iter, so the strip adds no cost to a repopulate. `ms/iter` moved in most scenarios (`combatGateFlipping` 0.00450 → 0.01580, `showFrameRepeat` 0.01057 → 0.02060), but [`perf.txt`](perf.txt) says timings are for orientation only.

**complexity: the addon grew, and density held.** 16733 → 18239 NLOC and 2275 → 2459 functions. Avg CCN held at 1.9. Avg NLOC moved 6.9 → 7.0 and avg tokens 53.7 → 54.7. Max CCN went 15 → 17 and warnings 0 → 1, both from `runTest` (below). There are no blind or crashed files.

**Band files: 3 → 4, none over the cap.** `tests/test_panel.lua` newly crossed at 1107 (960 at the previous run). `core/WhatGroup.lua` moved 1233 → 1251, `modules/Frame.lua` 1256 → 1320 and `tests/test_libka0s.lua` 1070 → 1117. All three are still under their 1450 and 1300 re-check triggers.

## Complexity watch list

**Functions warned on (CCN > 15):**

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `runTest` | 17 | `settings/Slash.lua` (`runTest@368-391`) | **Peel next, newly crossed.** It was CCN 12 at the previous run. TS-2 (`69b8c5c`) added the `sparse` verb: a fourth arm and a fourth `or` in the library-absent guard. This is verb dispatch plus an `or`-chain guard, not tangled control flow. The release gate wants zero functions above CCN 15, so it is owed before the next tag. |

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/WhatGroup.lua` | 1251 | Accepted, with a trigger, carried. Tracked under the `layout-§1`, `automated-tests-§4` row of `docs/ARCHITECTURE.md`'s `## Documented deviations`. Under its 1450 trigger |
| 1000–1500 (on notice) | `modules/Frame.lua` | 1320 | Accepted, with a trigger, carried. Same deviation row; under its 1450 trigger |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1117 | Accepted, carried. Case count, not tangle; 1 of 3 release runs; re-check at 1300 |
| 1000–1500 (on notice) | `tests/test_panel.lua` | 1107 | **Accepted, newly crossed.** Case count, not tangle: 95 functions at avg CCN 1.8. 0 of 3 release runs; re-check at 1300 |

The runner carried three dispositions forward and left two cells blank (`runTest` and `tests/test_panel.lua`). Both are ruled on in [`../RESULTS.md`](../RESULTS.md), which holds the full text. This is not a release run, so no shelf-life count moved. The deviation row's trigger ("a function in either passes CCN 15") names `core/WhatGroup.lua` and `modules/Frame.lua`, and `runTest` lives in neither, so it does not fire.

## Actions

1. **`combatGateFlipping` perf regression, from `4dc5bf8` (TS-1).** In `modules/FrameLayout.lua`, make `placeBody` (the strip's `onOffset` callback) a no-op when the offset has not changed, or re-place the body only on the strip's own show and hide rather than on every window edge. Then re-measure to 7 api/iter and under the 936-byte ceiling. This is new here: it has no deviation ID or review finding, and it is filed as a side-finding row. It blocks the tag (`automated-tests-§3`).
2. **`runTest` at CCN 17, from `69b8c5c` (TS-2).** In `settings/Slash.lua`, take it back to 15 or under with a verb table, or with the guard read from a set of mode verbs. This is new here and filed as a side-finding row. It blocks the tag (zero functions above CCN 15).
