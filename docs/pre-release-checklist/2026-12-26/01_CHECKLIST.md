# WhatGroup: checklist, 2026-12-26 (standard v2.142.0)

Last release: 2.1.0-release (2026-12-17), 37 commits since. HEAD 1f8d18c on master.

| Id | Check | State | Evidence |
|---|---|---|---|
| releasing-§2.B1 | Clean, current default branch | pass | branch master = default; `git status --porcelain` empty (record left out); after `git fetch`, 0 ahead / 0 behind origin/master |
| releasing-§2.B2 | Vendored LibKa0s is the newest tag | pass | CLAUDE.md:56 v1.142.0 = newest remote tag v1.142.0 (byte identity proved in Step 2's battery) |
| releasing-§2.B3 | Standard reference current | pass | three places present (TOC X-Standard, README badge, CLAUDE.md); docs/midnight-quirks.md stamp v2.142.0 = current (b19e873) |
| releasing-§2.B4 | Four-suite battery | owed — Step 2 | bump-version Step 2 runs the battery (both halves); the commit gate was not run here |
| releasing-§2.B5 | Interface numbers current | pass | WhatGroup.toc:1 `120107` + AllowLoadGameType standard / ExcludeLoadGameType camelot (Retail shape, toc-file-§3); 120107 = the Live Retail interface the owner confirmed (`interface=120107`, owner ruling 2026-12-26, CommonTasks docs/2026-12-26-RELEASE/00_PLAN.md); README badge Midnight-12.1.7 matches (`badges_match` true) |
| releasing-§2.B6 | Quirks catalogs current | pass | docs/midnight-quirks.md present, stamp v2.142.0; no docs/forever-quirks.md (not expected, Clients retail) |
| releasing-§2.B7 | Dual-client loads clean | n/a | roster Clients is Retail (single client) |
| releasing-§2.B8 | No smoke debt since last release | pass | 7 checks new since 2.1.0-release (PANEL-24, DIAG-1, DIAG-35, DIAG-36, WT-1, SKIN-46, SKIN-47), all cleared; `smoke.blocking` empty |
| releasing-§2.B9 | No open critical/high bug | pass | `timeout 30 gh issue list --repo tusharsaxena/WhatGroup --state open --label bug --label severity:critical` and `severity:high`: both empty (rc 0) |
| releasing-§2.B10 | Changed schema has upgrade test | n/a | `schema.changed` false: NS.SCHEMA_VERSION 2 at tag and HEAD (core/Database.lua:27), no migration file changed |
| releasing-§2.B11 | Changed hot paths have fresh capture | n/a | no hot path changed since 2.1.0-release (files below); nothing but README and docs changed since this morning's reading. The OnUpdate in the diff is the long-frame watch, debug-only and gated (libs/LibKa0s/DebugLogTiming.lua:209; core/DebugLogSetup.lua does not ask for it). The addon holds no performance-§12 exemption (docs/ARCHITECTURE.md:419) |
| releasing-§2.B12 | Version named everywhere | owed — Step 4 | TOC 2.1.0 = at tag 2.1.0; bump not yet run |
| releasing-§2.B13 | No doc drift outside README | pass | report-only sync-docs analysis, this morning's full pass (clean) plus the delta since fd1c847: only README.md, docs/midnight-quirks.md (stamp) and the new docs/test-sim/2026-12-26/ bundle changed; README Tests badge 1221 = docs/test-cases.md:1462 Total 1221; nothing to change |
| releasing-§2.B14 | CurseForge page matches repo | owed — after the bump | published (WhatGroup.toc X-Curse-Project-ID 1489907); docs/curseforge.json present at HEAD; `/dev-copilot:wow-update-curseforge-project apply` once the bump is on master and pushed (releasing-§4 step 6) |
| releasing-§2.B15 | Test and sim data re-looked at | owed — Step 1b | bump-version Step 1b records it in the release bundle's ANALYSIS.md |
| releasing-§2.B16 | README passes wow-readme check | pass | README.md 136 lines; counter: lead 0, Getting started 171, The join flow 233, Notifications and master controls 120, The minimap button and key binding 112, Skins and fading 190, configuration line README.md:65 27, total 853; no table. How it works titled for the domain, README.md:67 `## How the group capture works`, and `/wg config` in the configuration line (3b11f9c, owner's B16 rulings of 2026-12-26). Other rules as this morning's pass (below) |
| releasing-§2.W1 | Older smoke debt | warn | 20 checks not new and not cleared: 19 blank, 1 failed (SKIN-32, docs/smoke-tests.md:1240, "Failed (owner, 2026-11-02): re-opened as R3-L3") |
| releasing-§2.W2 | Open lesser bugs and enhancements | warn | bug+medium 0, bug+low 0; enhancement 1: #2 "Validate the MapIDs and SpellIDs" (severity:medium) |
| releasing-§2.W3 | Screenshots older than the look | warn | newest media/screenshots/ commit 2026-12-13; visual commits since: 58cd0c8 teleport icon art cropped 0.08; cf72e9f debug console title "WhatGroup"; re-vendors v1.137.0 to v1.142.0 (SKIN-47 title band bounded). Fix: `/dev-copilot:wow-screenshot-showcase` |
| releasing-§2.W4 | Nothing for players changed | pass | `pkgmeta.nothing_for_players` false |

No id in the fetched releasing-§2 is missing from or retired against the command's descriptions; none of its descriptions is stale.

## B11: changed files judged

- modules/Frame.lua: the popup's open timer (`openTimer`/`preparePopup` marks). It runs on a popup open, not an OnUpdate, combat or tooltip handler.
- core/DebugLogSetup.lua: library-absent stub members and a comment declining the long-frame watch.
- modules/Diagnostics.lua: a `timing` section in the diagnostics report (debug-only).
- modules/FrameSkin.lua, settings/Panel.lua (`keep = true`), settings/OptionsSetup.lua (stubs), core/CoreSetup.lua (BRAND_SHORT): no hot handler.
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
| Version History (item 11) | pass | `- ` prefixes throughout; top row 2.1.0 = TOC |
| Credits (item 12) | pass | last; Open Iconic only, matching CLAUDE.md:57 icons; no font text |
| No bundled-library inventory (#58) | pass | none |
| No numbered lists | pass | none |
| No angle-bracket placeholders | pass | none |
| README-side slash parity | pass | every COMMANDS verb named except reset, resetall, version (excluded by the owner's ruling of 2026-12-26); every README verb exists |
| Links resolve | pass | #reporting-a-bug matches README.md:105 |
| De-AI pass | pass | no passage reads as generated |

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
