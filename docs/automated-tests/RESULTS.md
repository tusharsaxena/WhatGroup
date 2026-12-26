# Automated test results

<!-- Regenerated whole by tests/_kit/run-automated-tests.sh on every run. -->
<!-- This file is OVERWRITTEN IN PLACE — the git history of this one path is the trend line. -->
<!-- Everything here is generated EXCEPT the watch list's Disposition column. -->

One row per run. The frozen evidence for each is in the dated folder beside this file;
the analysis of a given run is its `ANALYSIS.md`.

**`lint` and `tests` gate the run and gate the commit** (`testing-§4`).
**`perf` and `complexity` never fail a run and never block a commit** — they are recorded,
read and compared, not thresholded (`performance-§9`, `performance-§10`).

**The tag is gated on all four suites at `pass`, plus zero functions above CCN 15**
(`automated-tests-§3`, *The release gate*), evaluated by `/dev-copilot:bump-version` from the
`manifest.json` the release run writes — not by this script, whose exit code is unchanged.

A `skip` is a suite that did not run at all. It is never a pass, and at the release gate it is
**NOT EVALUATED** rather than passed: install the tool and re-run. A `—` is a suite that was
not selected, which is a different fact again.

The **Tests** cell reads `passed/skipped/total`.

**Commit** is the short sha the run measured and **Tree** is whether that tree was clean at the
time. Both are read from git by the runner; neither is ever typed. A **dirty** row measured bytes
that no sha can bring back, so it is kept as an experiment honestly labeled rather than dropped —
and a release record is refused outright on a dirty tree, so no release row can be one.

A row reading `unknown` in both cells was recorded before the runner emitted them. That is what
the record holds about those runs — it is not `clean`, and it is not reconstructed from git
archaeology, for the same reason a skip is never a pass (`automated-tests-§4`).

| Run | Commit | Tree | Version | Lint w/e | Files | Tests | Perf | NLOC | Funcs | Avg NLOC | Avg CCN | Max CCN | CCN warn | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| [`20261226-134214`](20261226-134214/) | `8234a8e` | clean | 2.1.1 → 2.2.0 | 0/0 | 82 | 1221/1/1222 | pass (budgets 15/15) | 19154 | 2595 | 6.9 | 1.9 | 15 | 0 | **green** |
| [`20261226-114016`](20261226-114016/) | `1f8d18c` | clean | 2.1.0 → 2.1.1 | 0/0 | 82 | 1221/1/1222 | pass (budgets 15/15) | 19154 | 2595 | 6.9 | 1.9 | 15 | 0 | **green** |
| [`20261217-224016`](20261217-224016/) | `9e3e85f` | clean | 2.0.0 → 2.1.0 | 0/0 | 81 | 1209/1/1210 | pass | 18851 | 2545 | 7.0 | 1.9 | 15 | 0 | **green** |
| [`20261210-234527`](20261210-234527/) | `e2b3f16` | clean | 1.6.0 → 2.0.0 | 0/0 | 79 | 1183/1/1184 | pass | 18272 | 2466 | 7.0 | 1.9 | 15 | 0 | **green** |
| [`20261209-220926`](20261209-220926/) | `a3d36b6` | clean | 1.6.0 | 0/0 | 79 | 1183/1/1184 | pass | 18272 | 2466 | 7.0 | 1.9 | 15 | 0 | **green** |
| [`20261209-190953`](20261209-190953/) | `ef36a91` | clean | 1.6.0 | 0/0 | 79 | 1181/1/1182 | fail | 18239 | 2459 | 7.0 | 1.9 | 17 | 1 | **amber** |
| [`20261104-042405`](20261104-042405/) | `a76ac32` | clean | 1.6.0 | 0/0 | 77 | 1099/1/1100 | pass | 16733 | 2275 | 6.9 | 1.9 | 15 | 0 | **green** |
| [`20261101-203232`](20261101-203232/) | `ff48679` | clean | 1.6.0 | 0/0 | 76 | 1082/1/1083 | pass | 16422 | 2228 | 6.9 | 1.9 | 15 | 0 | **green** |
| [`20261101-142923`](20261101-142923/) | `677fa0a` | clean | 1.6.0 | 0/0 | 76 | 1053/1/1054 | pass | 16325 | 2189 | 7.0 | 1.9 | 15 | 0 | **green** |
| [`20261101-025620`](20261101-025620/) | `1540bd8` | clean | 1.6.0 | 0/0 | 76 | 1046/1/1047 | pass | 16190 | 2171 | 7.0 | 1.9 | 15 | 0 | **green** |
| [`20261101-001230`](20261101-001230/) | `dbf4b39` | clean | 1.6.0 | 0/0 | 76 | 1046/1/1047 | pass | 16190 | 2171 | 7.0 | 1.9 | 15 | 0 | **green** |
| [`20261031-212737`](20261031-212737/) | `64f2db9` | clean | 1.6.0 | 0/0 | 76 | 1046/1/1047 | pass | 16177 | 2170 | 7.0 | 1.9 | 15 | 0 | **green** |
| [`20261031-202312`](20261031-202312/) | `5ac9075` | clean | 1.6.0 | 0/0 | 72 | 1045/1/1046 | fail | 16125 | 2167 | 7.0 | 1.9 | 15 | 0 | **amber** |
| [`20261009-191829`](20261009-191829/) | `22838c3` | clean | 1.5.0 → 1.6.0 | 0/0 | 59 | 933/1/934 | pass | 13733 | 1829 | 7.1 | 1.9 | 15 | 0 | **green** |
| [`20260927-031637`](20260927-031637/) | `62680d3` | clean | 1.5.0 | 0/0 | 56 | 824/0/824 | pass | 12183 | 1591 | 6.7 | 1.8 | 13 | 0 | **green** |
| [`20260927-030357`](20260927-030357/) | `30c0b53` | clean | 1.4.0 → 1.5.0 | 0/0 | 54 | 824/0/824 | pass | 12164 | 1591 | 6.7 | 1.8 | 13 | 0 | **green** |
| [`20260926-193120`](20260926-193120/) | `a6e144b` | clean | 1.4.0 | 0/0 | 54 | 824/0/824 | pass | 12164 | 1591 | 6.7 | 1.8 | 13 | 0 | **green** |
| [`20260926-160442`](20260926-160442/) | `54ef2f1` | clean | 1.4.0 | 0/0 | 54 | 823/0/823 | pass | 12141 | 1589 | 6.7 | 1.8 | 15 | 0 | **green** |
| [`20260924-111851`](20260924-111851/) | `011b39c` | clean | 1.4.0 | 0/0 | 50 | 775/0/775 | pass | 11285 | 1471 | 6.7 | 1.8 | 13 | 0 | **green** |
| [`20260916-184548`](20260916-184548/) | unknown | unknown | 1.4.0 | 0/0 | 45 | 667/0/667 | pass | 9903 | 1298 | 6.7 | 1.8 | 15 | 0 | **green** |
| [`20260916-094455`](20260916-094455/) | unknown | unknown | 1.4.0 | 0/0 | 42 | 632/0/632 | skip | 9129 | 1199 | 6.8 | 1.8 | 15 | 0 | **green** |
| [`20260910-234511`](20260910-234511/) | unknown | unknown | 1.3.0 → 1.4.0 | 0/0 | 41 | 568/0/568 | skip | 8065 | 1063 | 6.7 | 1.8 | 15 | 0 | **green** |
| [`20260908-181437`](20260908-181437/) | unknown | unknown | 1.3.0 | 0/0 | 40 | 554/0/554 | skip | 7702 | 1044 | 6.5 | 1.8 | 15 | 0 | **green** |
| [`20260825-103505`](20260825-103505/) | unknown | unknown | 1.3.0 | 0/0 | 16 | 485/485 | skip | 6377 | 906 | 6.4 | 1.7 | 15 | 0 | **green** |
| [`20260807-121935`](20260807-121935/) | unknown | unknown | 1.3.0 | 0/0 | 14 | 462/462 | skip | 6114 | 870 | 6.4 | 1.7 | 15 | 0 | **green** |
| [`20260807-114405`](20260807-114405/) | unknown | unknown | 1.3.0 | 0/0 | 14 | 462/462 | skip | 6095 | 866 | 6.4 | 1.7 | 20 | 1 | **green** |
| [`20260807-110421`](20260807-110421/) | unknown | unknown | 1.3.0 | 0/0 | 14 | 462/462 | skip | 6095 | 866 | 6.4 | 1.7 | 20 | 1 | **green** |
| [`20260807-022625`](20260807-022625/) | unknown | unknown | 1.3.0 | 0/0 | 14 | 462/462 | skip | 6095 | 866 | 6.4 | 1.7 | 20 | 1 | **green** |
| [`20260804-233335`](20260804-233335/) | unknown | unknown | 1.3.0 | 0/0 | 14 | 422/422 | skip | 5573 | 808 | 6.3 | 1.7 | 13 | 0 | **green** |
| [`20260804-215056`](20260804-215056/) | unknown | unknown | 1.3.0 | 0/0 | 14 | 422/422 | skip | 5573 | 808 | 6.3 | 1.7 | 0 | 0 | **green** |
| [`20260804-182231`](20260804-182231/) | unknown | unknown | 1.3.0 | 0/0 | 14 | 415/415 | skip | 5417 | 787 | 6.2 | 1.7 | 22 | 3 | **green** |

## Test suite

**1222 cases** — 1221 passed, 0 failed, 1 skipped. The generated inventory
[`20261226-134214/test-cases.md`](20261226-134214/test-cases.md) is the authority on which cases existed at this run;
`docs/test-cases.md` is that same list at HEAD.

Unchanged from the previous run at 1222 cases.

**1 case(s) reported a `skip`.** A skip is counted in the total and never in `passed`, and at
the release gate it is NOT EVALUATED rather than passed (`automated-tests-§3`).

## Lint

**0 warnings / 0 errors over 82 files** (`luacheck .`).

Read that figure with its scope attached: `.luacheckrc` excludes 6 path(s) from it — `libs/`, `docs/audits/`, `docs/reviews/`, `docs/revendor/`, `_dev/`, `tests/_kit/` —
so nothing under them is in the count above. A `0/0` that never moves is partly a statement about
what was never looked at, which is why the exclusions are NAMED here on every run rather than left
to whoever thinks to open `.luacheckrc`.

## Perf

**8 scenarios** from `tests/perf.lua`; the measurements are in
[`20261226-134214/perf.json`](20261226-134214/perf.json).

| `scenario` | `iters` | `ms/iter` | `api/iter` | `bytes/iter` |
|---|---|---|---|---|
| `cooldownTick` | 2000 | 0.00266 | 2.0 | 240.4 |
| `formatDurationLong` | 2000 | 0.00092 | 0.0 | 34.5 |
| `formatDurationShort` | 2000 | 0.00048 | 0.0 | 0.8 |
| `combatGateSteady` | 2000 | 0.00040 | 0.0 | 0.0 |
| `combatGateFlipping` | 2000 | 0.01170 | 7.5 | 912.4 |
| `showFrameRepeat` | 500 | 0.02663 | 19.0 | 2936.8 |
| `applyScale` | 500 | 0.00030 | 1.0 | 0.0 |
| `applyAlpha` | 500 | 0.00063 | 1.0 | 0.0 |

**Frame budgets: 15 of 15 checks within budget** (`performance-§13`; the kit's
`perf_budget.lua`: ms against the budget times the machine factor, the other figures against
their ceilings).

| Check | Kind | Result | Figures |
|---|---|---|---|
| `popupFirstOpen` | open | ok | `ms=1.703/100 bytes=613944/625200 api=134/134 frames=16/16 widgets=0/0` |
| `popupRepaint` | repaint | ok | `ms=0.213/32 bytes=2367/2420 api=17/17 frames=0/0 widgets=0/0` |
| `combatGateFlip` | transition | ok | `ms=0.087/32 bytes=1431/1500 api=6/6 frames=0/0 widgets=0/0` |
| `cooldownTickFrame` | frame | ok | `ms=0.301/32 bytes=811/900 api=4/4 frames=0/0 widgets=0/0` |
| `testModeStart` | transition | ok | `ms=0.229/32 bytes=43018/43900 api=29/29 frames=1/1 widgets=0/0` |
| `testNotifyStart` | transition | ok | `ms=0.535/32 bytes=49878/50900 api=49/49 frames=1/1 widgets=0/0` |
| `scaleSliderWrite` | frame | ok | `ms=0.024/32 bytes=0/24 api=1/1 frames=0/0 widgets=0/0` |
| `generalFirstOpen` | open | ok | `ms=2.011/100 bytes=1054184/1067300 api=13/13 frames=7/7 widgets=22/22` |
| `tabNotifications` | transition | ok | `ms=2.059/32 bytes=996155/1035800 api=1/1 frames=0/0 widgets=37/37` |
| `tabWindow` | transition | ok | `ms=0.391/32 bytes=229409/229600 api=1/1 frames=0/0 widgets=7/7` |
| `tabSkin` | transition | ok | `ms=2.495/32 bytes=1283141/1305600 api=1/1 frames=0/0 widgets=48/48` |
| `tabKeybindings` | transition | ok | `ms=0.688/32 bytes=246070/265400 api=5/5 frames=0/0 widgets=8/8` |
| `tabMasterControls` | transition | ok | `ms=0.710/32 bytes=37176/708600 api=1/1 frames=0/0 widgets=0/20` |
| `reportList` | frame | ok | `ms=0.268/32 bytes=27197/27800 api=37/37 frames=0/0 lines=37/37 widgets=0/0` |
| `reportDiagnostics` | frame | ok | `ms=2.453/32 bytes=506706/517500 api=136/137 frames=16/16 lines=48/49 widgets=0/0` |

`perf` never fails a run and never blocks a commit — it is recorded, read and compared, not
thresholded (`performance-§9`). It does gate the **tag** (`automated-tests-§3`).

## Complexity watch list

Current as of [`20261226-134214`](20261226-134214/) — **this run's measurement, not its diff.** Max CCN **15** across 2595
functions, **0** of them warned on; 5 file(s) in the 1000–1500 band and 0 over the 1500 cap
(`layout-§1`).

Every row below is generated from this run's own `lizard` output. **The `Disposition` column is
the one authored cell in this file** (`automated-tests-§4`, *the one boundary*): it is carried
forward verbatim while its entry is unchanged, and left **blank** when the entry is new — a blank
cell is this file saying something crossed and nobody has ruled on it yet.

### Functions `lizard` warned on

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

### Files by `layout-§1` band

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/WhatGroup.lua` | 1267 | **Accepted, with a trigger — carried.** First recorded at 1143 in `20260924-111851` (it was 1099 when the 2026-09-23 review found it undispositioned, `WHATGROUP-R-14`; the stand-down, combat-end replay and status-handler work of that plan's WG-01..WG-29 added the rest); 1161 at `20260926-160442` (+18, `c0ce81c` DR-WG-02's read-only capture snapshot accessor); **1161 unchanged at `20260926-193120`** — the automated-tests sweep touched nothing in the file. **1161 unchanged at the 1.5.0 release run `20260927-030357`**, the first release run to carry it: 1 of 3 against `automated-tests-§4`'s shelf life. Length, not tangle: 47 functions at avg CCN 4.5, the worst the capture-status handler `WhatGroup@1035-1103` at CCN 13, none warned. No seam is split along today — the file is the AceAddon shell plus the capture pipeline it drives. **Re-check at 1450**, or on the first function in the file above CCN 15, whichever comes first; at 1450 the answer is a split (capture pipeline out of the shell), not another carry. **1161 unchanged at `20260927-031637`** (`62680d3`, the `tests/test_frame.lua` split, touched no production file): still 1 of 3, since that run is not a release run. **1340 at the 1.6.0 release run `20261009-191829`** (+179: the signed-up role, GI-WG-01, +73 net; the debug-coverage fill, DL-WG-02, +63; the profile callbacks, SP-WG-01, +21; the test-preview fix, WG-02, +15). This is the first sighted run (kit revision 35+), so the function figures above are superseded: 59 functions at avg CCN 4.3, the worst `WhatGroup.LFG_LIST_APPLICATION_STATUS_UPDATED@1199-1267` and `WhatGroup.ShowNotification@884-920` at CCN 13, none warned. **2 of 3** release runs against the shelf life, 110 lines under the 1450 trigger: at the next release it is owed the split (capture pipeline out of the shell) or a tracked deviation ID, not a third carry. **1367 at `20261031-202312`** (+27, the skin seam and picker's hooks, `1bb9555` and `6ad1367`, and `a2a3aab`'s teleport re-anchor fix): 59 functions at avg CCN 4.5, the worst `reloadProfile@246-290`, `WhatGroup.ShowNotification@911-947` and `WhatGroup.LFG_LIST_APPLICATION_STATUS_UPDATED@1226-1294` at CCN 13, none warned. Not a release run, so still 2 of 3; 83 lines under the 1450 trigger. **Peeled 2026-10-31 (FX-WG-SIZE):** 1233 after `core/Labels.lua` and `core/TestPreview.lua` left by pure moves. The capture pipeline shares its file-locals with the stand-down and the event handlers, so it stays, under the `layout-§1`, `automated-tests-§4` row in `docs/ARCHITECTURE.md`'s `## Documented deviations`. That row is this file's tracked deviation for the next release. **1251 at the 2.0.0 release run `20261210-234527`**, unchanged since the peel: carried under the tracked deviation row, so the shelf-life count no longer applies; 199 lines under the 1450 trigger. **1267 at the 2.1.0 release run `20261217-224016`** (+16: the window fade's fader registration, `beef094`, +12; the profile-reset picker hold, `3d9cafc`, +4 net): carried under the same tracked deviation row; 183 lines under the 1450 trigger. **1267 unchanged at the 2.2.0 release run `20261226-134214`** (the 2.1.1 release re-versioned to 2.2.0 on the owner's ruling; no code changed since `20261226-114016`): carried under the same tracked deviation row; 183 lines under the 1450 trigger. |
| 1000–1500 (on notice) | `modules/Frame.lua` | 1392 | **Accepted, with a trigger — re-stated.** 1063 at `20260916-184548`, 1173 at `20260924-111851` (+110, the teleport-deferral, soft-hide alpha and combat-end replay work of the 2026-09-23 plan), 1206 at `20260926-160442` (+33: `c0ce81c` DR-WG-02's `NS.FrameSnapshot` +24, `1ee4b86` M6-WG's launcher-click change +9 net), **1211 at `20260926-193120`** (+5, `a6e144b` WG-ATS-01's `isShownFlag` helper). Shape unchanged: small local functions plus one long flat builder (`buildFrame@619-883`, CCN 2 over 265 lines); 56 functions at avg CCN 3.8. The at-the-threshold note this cell carried is retired: WG-ATS-01 routed `NS.FrameSnapshot`'s two visibility coercions through `isShownFlag@1166-1168` (CCN 4), so `NS.FrameSnapshot@1173-1192` is down from **CCN 15 to 9**, and the file's worst function is now `WhatGroup:ShowFrame@1038-1091` at CCN 13, none warned. A new snapshot field still goes through a helper rather than another `and ... or false`. **Re-check at 1450** (`WHATGROUP-R-14`), or when `buildFrame` is peeled out, whichever comes first. **1211 unchanged at the 1.5.0 release run `20260927-030357`**, the first release run to carry it: 1 of 3 against `automated-tests-§4`'s shelf life. **1211 unchanged at `20260927-031637`** (`62680d3`, the `tests/test_frame.lua` split, touched no production file): still 1 of 3, since that run is not a release run. **1384 at the 1.6.0 release run `20261009-191829`** (+173: the debug-coverage fill, DL-WG-02, +96 net; the one-shot test preview, WG-02, +50; the secret-cooldown state, WG-01, +15). The line numbers above are superseded by this first sighted run: 64 functions at avg CCN 4.1, `buildFrame@742-1012` still CCN 2 over 271 lines, the worst `WhatGroup.ShowFrame@1207-1257` at CCN 11, none warned. **2 of 3** release runs against the shelf life, 66 lines under the 1450 trigger: the next release is owed the `buildFrame` peel or a tracked deviation ID, not a third carry. **1467 at `20261031-202312`** (+83: the Show window key binding, `e09af6f` and `a736bfc`, +54; the layers table and soft hide, `27befff` and `f664624`, +34; the skin paint, `116b5a8`, -5). **Peel next: this is past the 1450 trigger** (`WHATGROUP-R-14`) and 33 lines under the 1500 cap, so the file has no room for another feature. Still length, not tangle: 66 functions at avg CCN 4.1, the worst at CCN 11, none warned. `buildFrame@771-1040`, CCN 2 over 270 lines, is the seam to peel. Not a release run, so still 2 of 3. **Peeled 2026-10-31 (FX-WG-SIZE):** 1256 after `modules/FrameLayout.lua` (`buildFrame`'s regions) and `modules/FrameBinding.lua` (the key binding) left by pure moves, so the 1450 trigger is cleared. What is left shares `f`, `fields` and the soft-hide flags, and stays under the `layout-§1`, `automated-tests-§4` row in `docs/ARCHITECTURE.md`'s `## Documented deviations`. **1320 at the 2.0.0 release run `20261210-234527`**: carried under the same tracked deviation row; 130 lines under the 1450 trigger. **1368 at the 2.1.0 release run `20261217-224016`** (+48: the window fade, `beef094`, +42 net; the preview strip, `def317e`, +5; the one-line value cut, `3d9cafc`, +1 net): carried under the same tracked deviation row; 82 lines under the 1450 trigger, so the next feature here should peel first. **1392 at the 2.1.1 release run `20261226-114016`** (+24: the popup's open timer, `8a0c551` and `3923719`): carried under the same tracked deviation row; 58 lines under the 1450 trigger. **1392 unchanged at the 2.2.0 release run `20261226-134214`** (the 2.1.1 release re-versioned, no code changed): carried under the same tracked deviation row; 58 lines under the 1450 trigger. |
| 1000–1500 (on notice) | `tests/test_libka0s.lua` | 1144 | **Accepted — newly crossed.** 978 at the 1.5.0 release, **1037 at the 1.6.0 release run `20261009-191829`** (+59: the wiring cases for `/wg profile` via CliProfile, SP-WG-02; the library's debug sinks, DG-WG-01; the Options `addonName`, CA-WG-NM). Case count, not tangle: 69 functions at avg CCN 2.0. 1 of 3 release runs. Re-check at 1300, or split it by LibKa0s module the next time an adoption adds cases here. **1066 at `20261031-202312`** (+29, the LibKa0s re-vendors' wiring cases, mostly `08dd668` and `058a033`). Still case count, not tangle: 69 functions at avg CCN 2.1. Not a release run, so still 1 of 3; re-check at 1300. **1135 at the 2.0.0 release run `20261210-234527`** (+69 since `20261031-202312`, the re-vendor wiring and `/wg test` cases): **2 of 3** release runs. The next release owes the split by LibKa0s module or a tracked deviation ID, not a third carry. **1141 at the 2.1.0 release run `20261217-224016`** (+6, the Window rows' degraded-schema pin, `beef094`, and `3d9cafc`): **3 of 3 release runs, carried a third time without the split or a deviation ID. Owed now (anti-pattern #53):** split it by LibKa0s module or file a tracked deviation ID before the next release. **1144 at the 2.1.1 release run `20261226-114016`** (+3, `cf72e9f`): **4 of 4 release runs. Still owed, not cleared at this release** (anti-pattern #53): split it by LibKa0s module or add a tracked deviation row; reported with this release. **1144 unchanged at the 2.2.0 release run `20261226-134214`**, the 2.1.1 release re-versioned with no code change, so the count stays at 4 of 4. **Still owed** (anti-pattern #53): split it by LibKa0s module or add a tracked deviation row. |
| 1000–1500 (on notice) | `tests/test_panel.lua` | 1140 | **Accepted — newly crossed.** 960 at `20261104-042405`, 1107 here (+147 over five commits: the settings rework, `db4ec21`, `ae56ff4` and `32b3995`, and the LibKa0s v1.130.0 consumer work, `97693c9` and `015ecbc`). Case count, not tangle: 95 functions at avg CCN 1.8 (`complexity.txt`). 0 of 3 release runs. Re-check at 1300, or split it by panel page the next time a settings change adds cases here. **1107 at the 2.0.0 release run `20261210-234527`**: 1 of 3 release runs; re-check at 1300. **1107 unchanged at the 2.1.0 release run `20261217-224016`** (`beef094` changed one line): 2 of 3 release runs; re-check at 1300. The next release owes the split by panel page or a tracked deviation ID, not a third carry. **1140 at the 2.1.1 release run `20261226-114016`** (+33, `3923719`): **3 of 3 release runs. Owed now** (anti-pattern #53): split it by panel page or add a tracked deviation row before the next release; reported with this release. **1140 unchanged at the 2.2.0 release run `20261226-134214`**, the 2.1.1 release re-versioned with no code change, so the count stays at 3 of 3. **Still owed** (anti-pattern #53): split it by panel page or add a tracked deviation row. |
| 1000–1500 (on notice) | `tests/test_testmode.lua` | 1111 | **Accepted — newly crossed.** 840 at the 2.0.0 release run `20261210-234527`, 1111 here (+271 over four commits: the one-shot preview strip's cases, `def317e`, +160; the synthetic-id spy case, `afb6414`, +64; the `long` sample, `3d9cafc`, +33; the REL-FIX split of that spy case into helpers, `9e3e85f`, +14 net). Case count, not tangle: 97 functions at avg CCN 2.2, the worst at CCN 10. 1 of 3 release runs. Re-check at 1300, or split it by verb (test mode, notify preview, samples) the next time a test-mode change adds cases here. **1111 unchanged at the 2.2.0 release run `20261226-134214`** (the 2.1.1 release re-versioned, no code change): still 1 of 3 release runs; re-check at 1300. |

`lizard` counts every `and`/`or` short-circuit as a decision, so in Lua a run of
`t.k = rec.k or D.k` defaulting lines scores high with no visible branching at all: a large CCN
here usually means *this function defaults or guards a lot of fields* rather than *this function
is tangled*, and the two want different fixes (`performance-§10`).

