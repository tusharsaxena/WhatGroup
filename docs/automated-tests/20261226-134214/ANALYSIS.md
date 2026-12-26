# Analysis — 20261226-134214

- **Addon:** WhatGroup 2.1.1 (release run for 2.2.0, `manifest.json` `release`)
- **Verdict:** green
- **Commit:** 8234a8e (master)
- **Previous run:** 20261226-114016

## Headline

The release run for 2.2.0 is green on all four suites under the default (Retail) kit profile; WhatGroup
is Retail-only, so there is no Forever run. This run re-versions this morning's 2.1.1 release to 2.2.0
on the owner's ruling that every addon ships as 2.2.0. Nothing but the 2.1.1 version strings and the
pre-release record changed since the previous run, and every figure that is not a timing is identical
to it. Max CCN is 15 with 0 warnings, `blindFiles` 0 and `crashedFiles` 0, and the frame budgets hold
15 of 15, so all six release gates passed on the first run. The two test suites owed a split or a
deviation row are still owed (see the watch list).

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-114016 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 82 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 1221 passed, 1 skipped, 0 failed, 1222 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged (1222) |
| perf | pass | 8 scenarios, budgets 15/15 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | `api/iter` and `bytes/iter` identical; `ms/iter` within noise |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | unchanged |

| Metric | Value |
|---|---|
| Total NLOC | 19154 |
| Functions | 2595 |
| Avg NLOC / function | 6.9 |
| Avg CCN | 1.9 |
| Max CCN | 15 |
| Avg tokens / function | 54.5 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 5 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case is the diagnostics-contract opt-out case: WhatGroup keeps the default, so the case
above it holds the behavior. It is the standing skip the previous runs carried, in the total and not in
`passed`.

**Frame budgets (performance-§13).** 15 checks, none over. Each holds bytes, API calls, frames and AceGUI
widgets (and console lines for the report verbs), so none passes on ms alone. Every bytes, API, frames,
lines and widgets figure is the same as the previous run's. The largest ms per kind: open
`generalFirstOpen` 2.011 of 100, transition `tabSkin` 2.495 of 32, repaint `popupRepaint` 0.213 of 32,
frame `reportDiagnostics` 2.453 of 32 (`perf.txt`).

## What moved

- **lint:** nothing; 0/0 in 82 files both times.
- **tests:** nothing; 1222 cases, 0 failed, the same one skip.
- **perf:** the same 8 scenarios and 15 budget checks. `api/iter` and `bytes/iter` are identical in every
  scenario. `ms/iter` moved within noise in both directions (largest relative move `formatDurationLong`
  0.00059 → 0.00092, a sub-microsecond figure; `showFrameRepeat` 0.02280 → 0.02663).
- **complexity:** nothing; NLOC 19154, 2595 functions, Max CCN 15, the same five band files at the same
  lengths.

## Complexity watch list

**Functions `lizard` warned on:**

None.

**Files by band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/WhatGroup.lua` | 1267 | Carried under the tracked `layout-§1`, `automated-tests-§4` deviation row; unchanged |
| 1000–1500 (on notice) | `modules/Frame.lua` | 1392 | Carried under the same deviation row; unchanged, 58 under the 1450 trigger |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1144 | **Owed** (anti-pattern #53): split by LibKa0s module or a tracked deviation row; this re-version is the 2.1.1 release again, not a new release, so the count stays at 4 |
| 1000–1500 (on notice) | `tests/test_panel.lua` | 1140 | **Owed** (anti-pattern #53): split by panel page or a tracked deviation row; count stays at 3 |
| 1000–1500 (on notice) | `tests/test_testmode.lua` | 1111 | Accepted (carried; unchanged) |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (carried from the 2.1.1 release run
  `20261226-114016`, whose answer the lead gave on the owner's behalf from the owner-ordered test/sim
  re-look of 2026-12-26; nothing it covers changed since)
- **Files reviewed:** test-mode data `core/TestPreview.lua`, `core/SkinSetup.lua` (its `PREVIEW` table);
  simulator: no addon-owned scenarios, `core/TestPreview.lua` takes the shared sample from
  `LibKa0s-Sim-1.0`; suites `tests/test_testmode.lua`. The re-look's own inventory is
  `docs/test-sim/2026-12-26/01_INVENTORY.md`.
- **Commits since `2.1.0-release` touching them:** 0 (non-merge). The two commits since the previous run
  (`2458746` Release 2.1.1, `8234a8e` the pre-release record) touch none of them.
- **Note:** `docs/test-sim/2026-12-26/03_FIX_LIST.md` found nothing to add for this release (P1, P2 and
  P3 empty). The 2026-12-16 carry-overs (TS-1 onward) stay the owner's to rule on.

## Showcase

Showcase: captured at ccfb244 (2026-12-13), 14 UI commits since (the 13 the previous run counted plus
`2458746`, which changed only the version constant)

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `tests/test_libka0s.lua`: split it by LibKa0s module, or add a row to `docs/ARCHITECTURE.md`'s
   `## Documented deviations`; owed since the 2.1.0 release run.
2. `tests/test_panel.lua`: split it by panel page, or add a deviation row; owed since the 2.1.1 release
   run.
