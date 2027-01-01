# Analysis — 20270101-021458

- **Addon:** WhatGroup 2.2.0 (release run for 2.3.0, `manifest.json` `release`)
- **Verdict:** green
- **Commit:** 69ae524 (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-134214

## Headline

**RELEASE GATE PASSED** for 2.3.0. All four suites are green under the default (Retail) kit profile;
WhatGroup is Retail-only, so there is no Forever run. Since the 2.2.0 release run the suite grew by 30
cases, no function is above CCN 15, and all 15 frame budgets hold. Two of the five files in the
1000–1500 band left it. One thing to act on, not blocking: `tests/test_testmode.lua` is now accepted
for the third release running and is owed a split or a deviation row.

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 86 files |
| Tests | PASS | 0 failed of 1252 |
| Perf | PASS | 8 scenarios, budgets 15/15 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-134214 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 86 files | [`lint.txt`](lint.txt) | 82 → 86 files, still 0/0 |
| tests | pass | 1251 passed, 1 skipped, 0 failed, 1252 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | +30 cases (1222 → 1252) |
| perf | pass | 8 scenarios, budgets 15/15 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | scenario `api/iter` and `bytes/iter` identical; six budget checks have new counts or ceilings |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | averages level, totals up |

| Metric | Value |
|---|---|
| Total NLOC | 19755 |
| Functions | 2664 |
| Avg NLOC / function | 7.0 |
| Avg CCN | 1.9 |
| Max CCN | 15 |
| Avg tokens / function | 54.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 3 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

The one skipped case is the diagnostics-contract opt-out case: WhatGroup keeps the default, so the case
above it holds the behavior. It is the standing skip the previous runs carried, in the total and not in
`passed`.

**Frame budgets (performance-§13).** 15 checks, none over. Each also holds bytes, API calls, frames and
widgets, so none passes on ms alone. The largest ms per kind: open `generalFirstOpen` 2.013 of 100,
transition `tabSkin` 1.858 of 32, repaint `popupRepaint` 0.090 of 32, frame `reportDiagnostics` 1.798 of
32 (`perf.txt`).

## What moved

- **lint:** four more files, all in `tests/`: `test_debug_coverage.lua`, `test_libka0s_degraded.lua`,
  `test_panel_rows.lua` and `panel_fixture.lua`. The last three came from splitting two suites (`075aaf1`).
- **tests:** 1222 → 1252, 0 failed, the same one skip.
- **perf:** every scenario has the same `api/iter` and `bytes/iter`. In the budgets:
  - `tabWindow` went from 7 widgets to 8 and 229409 to 256713 bytes, for the Tool window scale row (`e4703d6`).
  - `tabNotifications` went from 37 widgets to 38 and 996155 to 1022755 bytes, for the Group checkbox (`6465b1f`).
  - `reportList` went from 37 calls and lines to 39, one for each of those two settings.
  - `reportDiagnostics` went from 136 calls to 139 and 48 lines to 50, the debug coverage fill (`d20d125`) among the
    causes.
  - `tabMasterControls` measured the same; its ceiling came down from 708600 bytes to 38000 and from 20
    widgets to 0 (`94d678d`).
  - `generalFirstOpen` rose from 1054184 to 1056424 bytes, under the same ceiling.
  - No time budget changed. The `ms` figures are mostly lower than last time, which is machine noise.
- **complexity:** NLOC 19154 → 19755 and functions 2595 → 2664. Avg NLOC went from 6.9 to 7.0 and avg
  tokens from 54.5 to 54.8; avg CCN stayed at 1.9 and max CCN at 15. The addon grew and did not get denser.
  `tests/test_libka0s.lua` and `tests/test_panel.lua` left the band.

## Complexity watch list

**Functions `lizard` warned on:**

None. Three sit at CCN 15 exactly, as they did in the previous run, so one more branch in any of them fails
the release gate: `reloadProfile` in `core/WhatGroup.lua`, `trackedMarkdown` in
`tests/test_doc_structure.lua` and `encode` in `tests/perf.lua`.

**Files by band:**

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/WhatGroup.lua` | 1280 | Carried under the tracked `layout-§1`, `automated-tests-§4` deviation row; +13, 170 under the 1450 trigger |
| 1000–1500 (on notice) | `modules/Frame.lua` | 1413 | Carried under the same deviation row; +21, 37 under the 1450 trigger, so the next feature here peels first |
| 1000–1500 (on notice) | `tests/test_testmode.lua` | 1169 | **Owed** (anti-pattern #53): third release run as accepted (2.1.0, 2.2.0, 2.3.0); split by verb or add a deviation row. Question `BAND:tests/test_testmode.lua` |

The 2.2.0 record kept `tests/test_testmode.lua` at "1 of 3" because it re-versioned 2.1.1. That missed a
step: 2.1.1 and 2.2.0 together are one release run after 2.1.0, so 2.2.0 was the second and this is the third.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. Read from `docs/test-sim/2026-12-31-3/`, which
  was made for this release and still holds for it.
- **Files reviewed:** test-mode data `core/TestPreview.lua` (default, `sparse`, `long` and `raid`) and the
  skin picker's preview in `core/SkinSetup.lua`; simulator: none, the leader comes from `LibKa0s-Sim-1.0`'s
  shared sample; suites `test_testmode`, `test_real_name`, `test_frame`, `test_notify`, `test_skin_picker`,
  `test_disabled` and `test_debug_coverage`. The inventory is `docs/test-sim/2026-12-31/01_INVENTORY.md`,
  which the newest bundle carries over.
- **Commits since `2.2.0-release` touching them:** 4 (`2765128`, `5657b15`, `6465b1f`, `d20d125`; merges
  left out). Only `2765128` touches the sample data.
- **Note:** the newest look found nothing to change. An earlier look for this same release,
  `docs/test-sim/2026-12-30/`, did refresh the samples in `2765128`: an unknown leader in `sparse`, the
  server's playstyle text in `long`, and the new `raid` sample. No row is left open.

## Actions

1. `tests/test_testmode.lua`: split it by verb (test mode, notify preview, samples), or add a row to
   `docs/ARCHITECTURE.md`'s `## Documented deviations`. New here; asked of the owner as
   `BAND:tests/test_testmode.lua`. It does not block 2.3.0.
