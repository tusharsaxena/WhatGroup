# WhatGroup: checklist, 2026-12-26 (standard v2.142.0)

Last release: 2.1.0-release (2026-12-17), 40 commits since. HEAD 961c18a on master. Re-run after the re-version to 2.2.0 (961c18a, merged and pushed) on the owner's ruling, and both CurseForge sync passes.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | branch master = default; `git status --porcelain` empty (record left out); after `git fetch`, 0 ahead / 0 behind origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:56 v1.142.0 = newest remote tag v1.142.0; byte identity proved by the commit gate (B4) |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC X-Standard, README badge, CLAUDE.md); docs/midnight-quirks.md stamp v2.142.0 = current |
| releasing-§2.B4 | Four-suite battery | pass | check: `ka0s-bounded lua tests/run.lua` 1221 passed, 0 failed, 1 skipped (1222); `ka0s-bounded luacheck .` 0 warnings / 0 errors in 82 files; `python3 -m unittest discover -s tools/seeds -p 'test_*.py'` OK. bump: docs/automated-tests/20261226-134214/manifest.json (committed in 961c18a, run at 8234a8e, release 2.2.0) verdict green, lint/tests/perf/complexity all `pass` (tests 1221/0/1, perf 15 budgets 0 over), complexity warnings 0, maxCcn 15, blindFiles 0 |
| releasing-§2.B5 | Interface numbers current | pass | WhatGroup.toc:1 `120107` + AllowLoadGameType standard / ExcludeLoadGameType camelot (Retail shape, toc-file-§3); 120107 = the Live Retail interface the owner confirmed (`interface=120107`, owner ruling 2026-12-26, CommonTasks docs/2026-12-26-RELEASE/00_PLAN.md); README badge Midnight-12.1.7 matches (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md present, stamp v2.142.0; no docs/forever-quirks.md (not expected, Clients retail) |
| releasing-§2.B7 | Dual-client loads clean | n/a | roster Clients is Retail (single client) |
| releasing-§2.B8 | No smoke debt since last release | pass | 7 checks new since 2.1.0-release (PANEL-24, DIAG-1, DIAG-35, DIAG-36, WT-1, SKIN-46, SKIN-47), all cleared; `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/WhatGroup --state open --label bug --label severity:critical` and `severity:high`: both empty (rc 0) |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: NS.SCHEMA_VERSION 2 at tag and HEAD (core/Database.lua:27), no migration file changed |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | no hot path changed since 2.1.0-release (files below); since the morning's run only the bumps' version strings changed (core/WhatGroup.lua `VERSION`, 2458746 and 961c18a). The OnUpdate in the diff is the long-frame watch, debug-only and gated (libs/LibKa0s/DebugLogTiming.lua:209; core/DebugLogSetup.lua does not ask for it). The addon holds no performance-§12 exemption (docs/ARCHITECTURE.md:419) |
| releasing-§2.B12 | Version named everywhere | pass | WhatGroup.toc `## Version: 2.2.0`; README.md:121 Version History top row `2.2.0 | 2026-12-26`; core/WhatGroup.lua `WhatGroup.VERSION = "2.2.0"`; docs/slash-dispatch.md help header `v2.2.0`; tests/wow_mock.lua `Version = "2.2.0"`, tests/test_envsetup.lua and tests/test_launcher.lua rolled (961c18a); no README version badge; `git grep 2.1.1` outside frozen bundles and libs/: none (docs/revendor/ hits are version keys); `2.1.0` only in history rows, the dated measurement note docs/performance.md:214 and client-build citations |
| releasing-§2.B13 | No doc drift outside README | pass | report-only sync-docs analysis: the morning's pass (clean) plus the delta 1f8d18c..961c18a (2458746 the 2.1.1 bump, 8234a8e its record, 961c18a the 2.2.0 re-version): version strings in the TOC, README, core/WhatGroup.lua, docs/slash-dispatch.md and three test files, plus the release bundles 20261226-114016 and 20261226-134214 and their RESULTS.md rows; README Tests badge 1221 = docs/test-cases.md:1462 Total 1221 = gate total; nothing to change |
| releasing-§2.B14 | CurseForge page matches repo | pass | published (WhatGroup.toc:15 X-Curse-Project-ID 1489907); docs/curseforge.json present at HEAD. Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/CF_SYNC.md: the lead ran `/dev-copilot:wow-update-curseforge-project apply` for every published addon after the push; its *Second pass* section, after the 2.2.0 re-version was pushed: WhatGroup's save PUT answered 200 carrying `<td>2.2.0</td>`, the public page shows `2.2.0	2026-12-26` at the top of Version History, name, slug and summary still equal the repo; no other managed source changed since the 2026-12-24/25 sync. No browser opened by this run (one browser, the lead's) |
| releasing-§2.B15 | Test and sim data re-looked at | pass | docs/automated-tests/20261226-134214/ANALYSIS.md:78-91 "Preview and simulation data", Answer: Current (carried from the 2.1.1 run 20261226-114016; 2026-12-26 re-look, docs/test-sim/2026-12-26/03_FIX_LIST.md found nothing to add; no covered file changed since) |
| releasing-§2.B16 | README passes wow-readme check | pass | README.md 137 lines; the bumps added only the top Version History row, now `2.2.0` (README.md:121); counter unchanged from the morning: lead 0, Getting started 171, The join flow 233, Notifications and master controls 120, The minimap button and key binding 112, Skins and fading 190, configuration line README.md:65 27, total 853; no table. Rule table below |
| releasing-§2.W1 | Older smoke debt | warn | 20 checks not new and not cleared: 19 blank, 1 failed (SKIN-32, docs/smoke-tests.md:1240, "Failed (owner, 2026-11-02): re-opened as R3-L3") |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bug+medium 0, bug+low 0; enhancement 1: #2 "Validate the MapIDs and SpellIDs" (severity:medium) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest media/screenshots/ commit 2026-12-13; visual commits since: 58cd0c8 teleport icon art cropped 0.08; cf72e9f debug console title "WhatGroup"; re-vendors v1.137.0 to v1.142.0 (SKIN-47 title band bounded). Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

No id in the fetched releasing-§2 is missing from or retired against the command's descriptions; none of its descriptions is stale.

## B11: changed files judged

- modules/Frame.lua: the popup's open timer (`openTimer`/`preparePopup` marks). It runs on a popup open, not an OnUpdate, combat or tooltip handler.
- core/DebugLogSetup.lua: library-absent stub members and a comment declining the long-frame watch.
- modules/Diagnostics.lua: a `timing` section in the diagnostics report (debug-only).
- modules/FrameSkin.lua, settings/Panel.lua (`keep = true`), settings/OptionsSetup.lua (stubs), core/CoreSetup.lua (BRAND_SHORT), core/WhatGroup.lua (the bump's VERSION string): no hot handler.
- Vendored libs/LibKa0s (v1.137.0 to v1.142.0): the one OnUpdate change is DebugLogTiming's gated watch. WhatGroup does not use TooltipBlock or Stepper (it uses LibKa0s-Tooltip-1.0).

## B16: README check (wow-readme check, Steps 0-2)

| Rule | Result | Findings |
|---|---|---|
| Section order, no logo | pass | canonical order through Credits |
| H1 (item 1) | pass | README.md:1 `# WhatGroup (Retail)` |
| Badge row and keep-in-sync (item 2, #59) | pass | Midnight-12.1.7 = TOC 120107; CurseForge badge with project id; `<br>`; standard badge bare; Tests 1221/1221 = test-cases.md Total |
| Description and clients sentence (item 3) | pass | two paragraphs, then "Retail only." plus reason README.md:16 (item 3's configuration line is a MAY) |
| Screenshots (item 4) | pass | README.md:18, four captioned images |
| Usage (item 5, #148) | pass | 5 sub-sections, no lead, all under 300, total 853, Getting started first, skin sentence in "Skins and fading", configuration line README.md:65, no table |
| How it works (item 6) | pass | README.md:67 `## How the group capture works` |
| FAQ, Troubleshooting (items 7, 8) | pass | tables; report row README.md:103 |
| Reporting a bug (item 9) | pass | fixed text with `/wg` |
| Issues (item 10) | pass | github.com/tusharsaxena/WhatGroup/issues |
| Version History (item 11) | pass | `- ` prefixes throughout; top row 2.2.0 (2026-12-26) = TOC |
| Credits (item 12) | pass | last; Open Iconic only, matching CLAUDE.md:57 icons; no font text |
| No bundled-library inventory (#58) | pass | none |
| No numbered lists | pass | none |
| No angle-bracket placeholders | pass | none (only `<br>` in the history rows) |
| README-side slash parity | pass | every COMMANDS verb named except reset, resetall, version (excluded by the owner's ruling of 2026-12-26); every README verb exists |
| Links resolve | pass | #reporting-a-bug matches README.md:105 |
| De-AI pass | pass | no passage reads as generated; the top 2.2.0 row reads plainly |

### Usage outline

| # | Sub-section | Words |
|---|---|---|
| — | (lead) | 0 |
| 1 | Getting started | 171 |
| 2 | The join flow | 233 |
| 3 | Notifications and master controls | 120 |
| 4 | The minimap button and key binding | 112 |
| 5 | Skins and fading | 190 |
| — | (configuration line, README.md:65) | 27 |
|   | **Total** (target about 1250, cap 1500) | 853 |

## W1: older open checks, by theme (20)

SLASH-1, SLASH-13; PANEL-23; POPUP-10; SKIN-1, SKIN-6, SKIN-19, SKIN-31, SKIN-32 (failed), SKIN-34 to SKIN-44. States: 19 blank, 1 failed.
