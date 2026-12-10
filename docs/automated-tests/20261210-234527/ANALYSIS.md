# Analysis — 20261210-234527

- **Addon:** WhatGroup 1.6.0 → 2.0.0 (release run, `--release 2.0.0`)
- **Verdict:** green
- **Commit:** e2b3f16af3c4143f3f6895de17e4538bf5e76e67 (feat/2026-12-10-release-2.0.0), clean
- **Previous run:** [`20261209-220926`](../20261209-220926/)

## Headline

This is the 2.0.0 release run, and all six release gates pass: lint, tests, perf and complexity are `pass`, no function is above CCN 15, and the complexity suite is sighted with `blindFiles` 0 and `crashedFiles` 0 ([`manifest.json`](manifest.json)). Nothing moved against the previous run apart from perf timings, which are for orientation only. Nothing here blocks the tag.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-220926 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 79 files | [`lint.txt`](lint.txt) | none: 79 files, still 0/0 |
| tests | pass | 1183 passed, 1 skipped, 0 failed, 1184 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | none: 1184 cases, the same skip |
| perf | pass | 8 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | api/iter and bytes/iter held in all 8; ms/iter moved, orientation only |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | none: NLOC, functions and every average held |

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

**tests** passes with one skip, the same case as the previous run: the kit's diagnostics-contract arm for an addon that opts out of turning logging on ([`tests.txt`](tests.txt), the `SKIP` line). WhatGroup keeps the default, so the case above it holds the contract. The skip is counted in the total and not in `passed`.

The other three suites pass cleanly. This run was made under the Retail profile only: the roster's Clients value for WhatGroup is `retail`, so no Forever run is owed.

The run was tagged with the old version in `manifest.json`'s `addonVersion` (1.6.0) because the gate runs before any file is edited; `release` reads 2.0.0.

## What moved

This run measures `e2b3f16`, 6 non-merge commits past the previous row's `a3d36b6`: that run's own record (`b516aae`), the owner's smoke marks (`2da80b2`), two LibKa0s re-vendors (`3c76378` to v1.130.1 and kit revision 74, `10dd8da` to v1.131.0), the README title pass (`5f51968`) and the Interface bump to 120107 (`9cf6257`). None of them moved a recorded figure.

**lint: 0/0 held over the same 79 files** ([`lint.txt`](lint.txt)).

**tests: 1184 held, 0 failed, the same 1 skip** ([`tests.txt`](tests.txt)).

**perf: every scenario held in api/iter and bytes/iter** ([`perf.txt`](perf.txt)). `combatGateFlipping` stays at 7.0 / 912.0 and `showFrameRepeat` at 19.0 / 1648.2. ms/iter rose in every scenario, which [`perf.txt`](perf.txt) says is for orientation only; the run shared the machine with other bounded runs.

**complexity: unchanged.** NLOC 18272, 2466 functions, avg NLOC 7.0, avg CCN 1.9, avg tokens 54.7, max CCN 15, 0 warnings ([`complexity.txt`](complexity.txt)).

**Band files: 4, none over the cap, none newly crossed**, all at the previous run's line counts.

## Complexity watch list

**Functions warned on (CCN > 15):**

None. This is a release run, and the gate enforced it.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/WhatGroup.lua` | 1251 | Accepted, with a trigger, carried. Tracked under the `layout-§1`, `automated-tests-§4` row of `docs/ARCHITECTURE.md`'s `## Documented deviations`; under its 1450 trigger |
| 1000–1500 (on notice) | `modules/Frame.lua` | 1320 | Accepted, with a trigger, carried. Same deviation row; under its 1450 trigger |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1135 | Accepted, carried. Case count, not tangle; **2 of 3 release runs**; the next release owes a split or a deviation ID |
| 1000–1500 (on notice) | `tests/test_panel.lua` | 1107 | Accepted, carried. Case count, not tangle; 1 of 3 release runs; re-check at 1300 |

The runner carried every disposition forward and left no cell blank. The release-run counts above were added to each cell in [`../RESULTS.md`](../RESULTS.md).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:** test-mode data `core/TestPreview.lua`, `core/SkinSetup.lua` (its `PREVIEW` table, the skin picker's test-mode preview spec); simulator: no addon-owned scenarios, `core/TestPreview.lua` takes the shared sample from `LibKa0s-Sim-1.0`; suites `tests/test_testmode.lua`
- **Commits since the previous release touching them:** 29 (since `1.6.0-release`), against 78 that touched `core/`, `modules/` or `settings/`
- **Note:** refreshed by the 2026-12-09 test and sim mode pass, `docs/test-sim/2026-12-09/` (01 to 04 plus `APPROVAL.md`). Its fix commits that touched the listed files are `4dc5bf8` (TS-1, the amber test strip), `69b8c5c` (TS-2, `/wg test sparse`), `43a502e` (the composer declares the test-mode default) and `be2dc27` (AT-SF-1, the strip built on test mode's first start). The pass's other commits, `b4e4682` (TS-5), `e392d6c` (TS-4) and `c5a11b2` (TS-6), touched suites and docs outside the list. TS-3 was deferred by the pass's approval until SF-1 is ruled on.

## Actions

1. **`tests/test_libka0s.lua` at 2 of 3 release runs.** The next release owes the split by LibKa0s module or a tracked deviation ID. Not new: the disposition has named it since the 1.6.0 release.
2. **Carried from the previous run's analysis:** the LibKa0s title dock re-anchoring a hidden strip (`libs/LibKa0s/Widgets.lua`, `lib.DockTestStrip`). This run does not measure it (`combatGateFlipping` held at 7.0 api/iter), and the fix belongs in LibKa0s.
