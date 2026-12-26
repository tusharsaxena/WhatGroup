# Analysis — 20261226-114016

- **Addon:** WhatGroup 2.1.0 (release run for 2.1.1, `manifest.json` `release`)
- **Verdict:** green
- **Commit:** 1f8d18c (master)
- **Previous run:** 20261217-224016

## Headline

The release run for 2.1.1 is green on all four suites under the default (Retail) kit profile; WhatGroup
is Retail-only, so there is no Forever run. Max CCN is 15 with 0 warnings, `blindFiles` 0 and
`crashedFiles` 0, and the frame budgets hold 15 of 15, so all six release gates passed on the first run.
Two test suites in the 1000–1500 band are past their shelf life without a split or a tracked deviation
row (see the watch list); nothing else needs action.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-224016 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 82 files | [`lint.txt`](lint.txt) | +1 file (81 → 82), still 0/0 |
| tests | pass | 1221 passed, 1 skipped, 0 failed, 1222 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +12 cases (1210 → 1222) |
| perf | pass | 8 scenarios, budgets 15/15 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | frame budgets new; `showFrameRepeat` bytes up, see below |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | NLOC +303, functions +50, max CCN 15 → 15 |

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

The one skipped case (`tests.txt` line 1174) is the diagnostics-contract opt-out case: WhatGroup keeps
the default, so the case above it holds the behavior. It is the standing skip the previous run carried,
in the total and not in `passed`.

**Frame budgets (performance-§13).** 15 checks, none over. Each holds bytes, API calls, frames and AceGUI
widgets (and console lines for the report verbs), so none passes on ms alone. The largest ms per kind:
open `generalFirstOpen` 2.458 of 100, transition `tabSkin` 2.942 of 32, repaint `popupRepaint` 0.119 of
32, frame `reportDiagnostics` 2.835 of 32 (`perf.txt`).

## What moved

- **lint:** 0/0 both times; one more file (82), the frame-budget file of PL-R.
- **tests:** 1210 → 1222 cases, 0 failed both times: PL-R's frame budgets and open timer, the kept tab
  bodies (PANEL-24, `3923719`), the debug console title (`cf72e9f`) and the re-vendors' wiring.
- **perf:** the same 8 scenarios, plus 15 frame-budget checks (`tests/perf_budgets.lua`, PL-R) that the
  previous run did not have. `api/iter` held in every scenario. `bytes/iter` held in every scenario but
  `showFrameRepeat` (1648.15 → 2936.82), whose path gained the popup's open timer (`8a0c551`:
  `preparePopup` now asks the debug log for an open timer and marks build, apply, fill and show on every
  open); its `ms/iter` rose with it (0.01197 → 0.02280). The other `ms/iter` figures moved within noise.
  The popup's open and repaint stay within their budget ceilings (`popupFirstOpen`, `popupRepaint`).
- **complexity:** NLOC 18851 → 19154 and functions 2545 → 2595; Avg CCN held at 1.9, Avg NLOC 7.0 → 6.9,
  tokens 54.9 → 54.5. Max CCN 15, at the limit and not over it.

## Complexity watch list

**Functions `lizard` warned on:**

None.

**Files by band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/WhatGroup.lua` | 1267 | Carried under the tracked `layout-§1`, `automated-tests-§4` deviation row; unchanged |
| 1000–1500 (on notice) | `modules/Frame.lua` | 1392 | Carried under the same deviation row; 1368 → 1392 (the open timer), 58 under the 1450 trigger |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1144 | **Owed** (fourth release run, anti-pattern #53): split by LibKa0s module or a tracked deviation row |
| 1000–1500 (on notice) | `tests/test_panel.lua` | 1140 | **Owed** (third release run, anti-pattern #53): split by panel page or a tracked deviation row |
| 1000–1500 (on notice) | `tests/test_testmode.lua` | 1111 | Accepted (carried; unchanged) |

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (Step 1b answered by the lead, delegated by the
  owner, from the owner-ordered test/sim re-look of 2026-12-26)
- **Files reviewed:** test-mode data `core/TestPreview.lua`, `core/SkinSetup.lua` (its `PREVIEW` table);
  simulator: no addon-owned scenarios, `core/TestPreview.lua` takes the shared sample from
  `LibKa0s-Sim-1.0`; suites `tests/test_testmode.lua`. The heuristic's
  `media/screenshots/showcase/social-preview.png` match is an image and is left out. The re-look's own
  inventory is `docs/test-sim/2026-12-26/01_INVENTORY.md`.
- **Commits since `2.1.0-release` touching them:** 0 (non-merge), against 8 that touched `core/`,
  `modules/` or `settings/` over the same span.
- **Note:** `docs/test-sim/2026-12-26/03_FIX_LIST.md` found nothing to add for this release (P1, P2 and
  P3 empty; nothing the release changed is a display element the sample would need to carry). The
  2026-12-16 carry-overs (TS-1 onward, old test-mode-only states) stay the owner's to rule on.

## Showcase

Showcase: captured at ccfb244 (2026-12-13), 13 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `tests/test_libka0s.lua`: split it by LibKa0s module, or add a row to `docs/ARCHITECTURE.md`'s
   `## Documented deviations`; owed since the 2.1.0 release run.
2. `tests/test_panel.lua`: split it by panel page, or add a deviation row; owed at this release run.
