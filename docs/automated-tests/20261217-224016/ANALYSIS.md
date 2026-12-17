# Analysis — 20261217-224016

- **Addon:** WhatGroup 2.0.0 → 2.1.0 (release run, `--release 2.1.0`)
- **Verdict:** green
- **Commit:** 9e3e85f26cc66b9c38fc989ba8fd4e2c6869dcf0 (feat/2026-12-17-release-2.1.0), clean
- **Previous run:** [`20261210-234527`](../20261210-234527/) (the 2.0.0 release run)

## Headline

This is the 2.1.0 release run, and all six release gates pass: lint, tests, perf and complexity are `pass`, no function is above CCN 15, and the complexity suite is sighted with `blindFiles` 0 and `crashedFiles` 0 ([`manifest.json`](manifest.json)). Every perf ceiling held. Nothing here blocks the tag, but `tests/test_libka0s.lua` has now been carried through three release runs without its split, and is owed one (see Actions).

It is the second gate run for this release. The first, on 2026-12-17 (run `20261217-215054` at `2415591`), was refused on complexity: a test case in `tests/test_testmode.lua` ("no sample hands its synthetic activityID to the client", `(anonymous)@969-998`) measured CCN 18. The record of that run is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/WhatGroup/`. One commit cleared it: `9e3e85f` (REL-FIX, the per-variant body moved to `checkSampleVariant`, with `hoverTeleport` and `checkSampleReads` beside it; every assertion kept). This bundle is the run on that commit.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-234527 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 81 files | [`lint.txt`](lint.txt) | files 79 → 81, still 0/0 |
| tests | pass | 1209 passed, 1 skipped, 0 failed, 1210 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 1184 → 1210 (+26), the same skip |
| perf | pass | 8 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | `combatGateFlipping` 7.0 → 7.5 api/iter and 912.0 → 912.4 bytes/iter; the other seven held |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +579, functions +79; band files 4 → 5 |

**Complexity in full**, from `manifest.json`'s `suites.complexity`:

| Metric | Value |
|---|---|
| Total NLOC | 18851 |
| Functions | 2545 |
| Avg NLOC / function | 7.0 |
| Avg CCN | 1.9 |
| Max CCN | 15 |
| Avg tokens / function | 54.9 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 5 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

**tests** passes with one skip, the same case as the previous run: the kit's diagnostics-contract arm for an addon that opts out of turning logging on ([`tests.txt`](tests.txt), line 1165). WhatGroup keeps the default, so the case above it holds the contract. The skip is counted in the total and not in `passed`.

This run was made under the Retail profile only: the roster's Clients value for WhatGroup is `retail`, so no Forever run is owed.

The run carries the old version in `manifest.json`'s `addonVersion` (2.0.0) because the gate runs before any file is edited; `release` reads 2.1.0.

## What moved

This run measures `9e3e85f`, 34 non-merge commits (48 with merges) past the previous row's `e2b3f16`: the 2.0.0 release commit, four LibKa0s re-vendors (v1.132.0, v1.133.0, v1.134.0 and v1.135.0, the last two with the standard), the LibKa0s#135 rows and `/wg test long` (`3d9cafc`), the real-name guard suite (`9a1ff59`), the window fade (`beef094`, FF-2), the TS2 test/sim pass, the `--jobs` docs, two doc syncs, the smoke marks and the REL-FIX.

**lint: 0/0 over 81 files**, up from 79 by `tests/test_frame_fade.lua` and `tests/test_real_name.lua` ([`lint.txt`](lint.txt)).

**tests: 1184 → 1210, 0 failed, the same 1 skip** ([`tests.txt`](tests.txt)). The new cases are the eleven window-fade cases, the real-name guard, the one-shot preview strip's six, the synthetic-id spy case and the `long` sample's cases. [`test-cases.md`](test-cases.md) is the authority.

**perf: seven scenarios held in api/iter and bytes/iter** ([`perf.txt`](perf.txt)). `combatGateFlipping` moved from 7.0 to 7.5 api/iter and from 912.0 to 912.4 bytes/iter, under its pinned ceiling of 936 (`tests/perf.lua`). The half call per iteration is in line with the window fade's fader joining the popup's show path (`beef094`), but it was not bisected. `tests/perf.lua` did not change in this range. ms/iter moved both ways and is for orientation only.

**complexity:** NLOC 18272 → 18851 and functions 2466 → 2545. Avg NLOC (7.0) and avg CCN (1.9) held; avg tokens 54.7 → 54.9. Max CCN stays 15, now reached by three functions: `encode` in `tests/perf.lua` and `trackedMarkdown` in `tests/test_doc_structure.lua` (both at 15 in the previous run) and, new at the limit, `reloadProfile` in `core/WhatGroup.lua` (`248-298`, 13 at the previous run), which gained the profile-reset picker hold in `3d9cafc`. A further branch there will refuse the next release.

**Band files: 5, none over the cap, one newly crossed**: `tests/test_testmode.lua` at 1111 (840 at the previous run).

## Complexity watch list

**Functions warned on (CCN > 15):**

None. This is a release run, and the gate enforced it.

**Files by `layout-§1` band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/WhatGroup.lua` | 1267 | Accepted, with a trigger, carried. Tracked under the `layout-§1`, `automated-tests-§4` row of `docs/ARCHITECTURE.md`'s `## Documented deviations`; 183 lines under its 1450 trigger |
| 1000–1500 (on notice) | `modules/Frame.lua` | 1368 | Accepted, with a trigger, carried. Same deviation row; 82 lines under its 1450 trigger |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1141 | Accepted, carried. Case count, not tangle; **3 of 3 release runs**, owed the split by LibKa0s module or a tracked deviation ID (anti-pattern #53) |
| 1000–1500 (on notice) | `tests/test_panel.lua` | 1107 | Accepted, carried. Case count, not tangle; 2 of 3 release runs; re-check at 1300 |
| 1000–1500 (on notice) | `tests/test_testmode.lua` | 1111 | **Newly crossed.** Accepted: case count, not tangle (97 functions at avg CCN 2.2); 1 of 3 release runs; re-check at 1300 |

The runner left the new file's disposition blank; the dispositions and release-run counts above were written into [`../RESULTS.md`](../RESULTS.md).

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:** test-mode data `core/TestPreview.lua`, `core/SkinSetup.lua` (its `PREVIEW` table); simulator: no addon-owned scenarios, `core/TestPreview.lua` takes the shared sample from `LibKa0s-Sim-1.0`; suites `tests/test_testmode.lua`. Dropped from the name match: `media/screenshots/showcase/social-preview.png` (an image, not data).
- **Commits since `2.0.0-release` touching them:** 4, against 4 that touched `core/`, `modules/` or `settings/` (no merges counted)
- **Note:** refreshed by the TS2 pass of the 2026-12-16 pre-release run, `docs/test-sim/2026-12-16/`: `20cf23c` (TS2-0, the re-look), `def317e` (TS2-1, the one-shot preview's amber strip), `afb6414` (TS2-2, no synthetic activityID reaches the client) and `1b1d4b4` (TS2-3, docs). Before it, `3d9cafc` added the `long` sample. TS2-4 to TS2-6 (old test-mode-only states) were deferred for the owner by that pass.

## Showcase

Showcase: captured at ccfb244 (2026-12-13), 4 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. **`tests/test_libka0s.lua` at 3 of 3 release runs.** It has been carried as Accepted through the 1.6.0, 2.0.0 and 2.1.0 release runs. It is owed the split by LibKa0s module or a tracked deviation ID (anti-pattern #53).
2. **Carried from the previous analyses:** the LibKa0s title dock re-anchoring a hidden strip (`libs/LibKa0s/Widgets.lua`, `lib.DockTestStrip`). The fix belongs in LibKa0s.
